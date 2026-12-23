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

salvar("efeitos")
