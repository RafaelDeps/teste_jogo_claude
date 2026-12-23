"""Objetos dos poderes. Uso: blender -b --factory-startup -P arte/modelos/efeitos/efeitos.py -- arte/modelos/efeitos"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "lutadores"))
from corpo import Parte, comecar, salvar  # noqa: E402

random.seed(4)
comecar()

# Pedra que sobe do chao: um bico grande e lascas abertas em volta. Origem no chao, raio perto de 1,3.
p = Parte("pedra")
p.cristal((0, -0.3, 0), (0.12, 2.1, -0.05), 0.5, "#9a8468", 6, 0.3)
for i in range(7):
    a = math.tau * i / 7 + random.uniform(-0.2, 0.2)
    alto = random.uniform(0.75, 1.45)
    tom = ("#7d6950", "#9a8468", "#b39c7c")[i % 3]
    p.cristal((0.5 * math.cos(a), -0.25, 0.5 * math.sin(a)), (1.15 * math.cos(a), alto, 1.15 * math.sin(a)), random.uniform(0.22, 0.32), tom,
              5, random.random())
for i in range(9):
    a = math.tau * i / 9
    p.cristal((1.1 * math.cos(a), -0.1, 1.1 * math.sin(a)), (1.35 * math.cos(a), 0.28, 1.35 * math.sin(a)), 0.14, "#6b5842", 4, i)

METAL, METAL_ESCURO, METAL_CLARO, COURO = "#8f97a1", "#4a515c", "#c6ccd3", "#7a5232"
AMARELO, LARANJA, LUZ = "#ffc81a", "#ff7a1a", "#ffb02a"

# Lata de tinta: origem no meio, deitada no eixo Y.
p = Parte("lata")
p.torno((0, 0, 0), [(0.17, -0.27), (0.2, -0.25), (0.2, 0.2), (0.17, 0.26)], "#e9edf0")
p.torno((0, -0.02, 0), [(0.204, -0.15), (0.207, -0.14), (0.207, 0.14), (0.204, 0.15)], "#ff2f92", brilho=0.4)
p.torno((0, 0.29, 0), [(0.12, -0.04), (0.12, 0.0), (0.07, 0.05)], METAL_ESCURO)
p.torno((0, 0.36, 0), [(0.05, -0.04), (0.05, 0.04)], "#ffffff")
p.bloco((0, 0, -0.205), (0.17, 0.17, 0.03), "#a8f01e", 0.9, brilho=0.6)

# Torreta: base fixa e cabeca que gira. Frente em -Z.
p = Parte("torreta_base")
for i in range(3):
    a = math.tau * i / 3 + 0.5
    p.tubo((0, 0.42, 0), (0.42 * math.cos(a), 0.05, 0.42 * math.sin(a)), 0.05, 0.04, METAL_ESCURO)
    p.bloco((0.42 * math.cos(a), 0.04, 0.42 * math.sin(a)), (0.16, 0.08, 0.16), METAL, 0.4)
p.torno((0, 0.46, 0), [(0.12, -0.08), (0.17, -0.04), (0.17, 0.04), (0.12, 0.08)], METAL)
p = Parte("torreta_cabeca")
p.bloco((0, 0.17, 0.02), (0.42, 0.32, 0.44), AMARELO, 0.35)
p.bloco((0, 0.2, 0.2), (0.34, 0.24, 0.18), METAL_ESCURO, 0.35)
p.bloco((0, 0.34, 0.0), (0.24, 0.06, 0.34), METAL, 0.35)
for s in (-1, 1):
    p.tubo((0.1 * s, 0.13, -0.15), (0.1 * s, 0.13, -0.58), 0.05, 0.05, METAL_ESCURO)
    p.torno((0.1 * s, 0.13, -0.56), [(0.055, -0.05), (0.072, -0.03), (0.072, 0.04), (0.05, 0.05)], METAL_CLARO, (0, 0, -1))
    p.bloco((0.2 * s, 0.17, 0.02), (0.05, 0.2, 0.3), METAL, 0.35)
p.torno((0, 0.27, -0.21), [(0.06, -0.02), (0.06, 0.02)], "#ff3a2a", (0, 0, -1), 1.0)

# Armas de mao: origem na empunhadura, cano ou cabo para -Y, que e para onde o punho aponta.
p = Parte("escopeta")
p.bloco((0, 0.02, 0.0), (0.12, 0.34, 0.2), COURO, 0.4)
p.bloco((0, 0.3, 0.05), (0.1, 0.34, 0.17), COURO, 0.4, (14, 0, 0))
p.bloco((0, -0.26, -0.03), (0.2, 0.32, 0.24), METAL, 0.3)
p.bloco((0, -0.3, -0.16), (0.09, 0.26, 0.05), LARANJA, 0.35, brilho=0.2)
for s in (-1, 1):
    p.tubo((0.062 * s, -0.36, -0.05), (0.062 * s, -1.02, -0.05), 0.064, 0.064, METAL_ESCURO)
    p.torno((0.062 * s, -1.04, -0.05), [(0.07, -0.05), (0.086, -0.03), (0.086, 0.03), (0.07, 0.05)], METAL_CLARO)
p.bloco((0, -0.66, 0.04), (0.17, 0.26, 0.12), COURO, 0.45)

p = Parte("marreta")
p.tubo((0, 0.35, 0), (0, -0.95, 0), 0.045, 0.05, METAL_ESCURO)
for i in range(4):
    p.torno((0, 0.25 - 0.12 * i, 0), [(0.05, -0.04), (0.06, 0), (0.05, 0.04)], COURO)
p.bloco((0, -1.05, 0.0), (0.42, 0.42, 0.78), METAL, 0.3)
p.bloco((0, -1.05, -0.38), (0.5, 0.5, 0.14), METAL_CLARO, 0.3)
p.bloco((0, -1.05, 0.05), (0.45, 0.14, 0.5), AMARELO, 0.3)
for s in (-1, 1):
    p.torno((0.11 * s, -1.05, 0.42), [(0.08, -0.08), (0.075, -0.02), (0.11, 0.1), (0.09, 0.11)], METAL_ESCURO, (0, 0, 1))
    p.torno((0.11 * s, -1.05, 0.5), [(0.07, -0.02), (0.07, 0.035)], LUZ, (0, 0, 1), 1.0)

p = Parte("bala")
p.tubo((0, 0, 0.16), (0, 0, -0.16), 0.07, 0.09, LUZ, 1.0)

salvar("efeitos")
