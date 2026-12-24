#!/usr/bin/env python3
"""Junta as fotos de antes (em cima) e depois (embaixo) de um lutador, feitas pelo fotografar.gd.
Uso: python3 -I ferramentas/lado_a_lado.py ANTES DEPOIS NOME SAIDA.jpg [corpo|rosto|poses|fera]"""
import sys
from pathlib import Path
from PIL import Image

antes, depois, nome, saida = sys.argv[1:5]
qual = sys.argv[5] if len(sys.argv) > 5 else "corpo"
VISTAS = {"rosto": ["rosto"], "corpo": ["corpo", "costas", "luta"], "fera": ["frente", "costas"], "poses": ["pose_guarda", "pose_dash", "pose_subindo", "pose_vitoria", "pose_voando"]}[qual]
linhas = []
for pasta in (antes, depois):
    fotos = [Image.open(Path(pasta) / f"{nome}_{v}.png").convert("RGB") for v in VISTAS]
    fotos = [f.crop((f.width * 0.16, 0, f.width * 0.84, f.height)) for f in fotos]
    linhas.append(fotos)
if qual == "rosto":
    pares = [[linhas[0][0], linhas[1][0]]]
else:
    pares = linhas
w, h = pares[0][0].size
tudo = Image.new("RGB", (w * len(pares[0]), h * len(pares)))
for y, linha in enumerate(pares):
    for x, f in enumerate(linha):
        tudo.paste(f, (x * w, y * h))
tudo.thumbnail((2400, 1800))
tudo.save(saida, quality=90)
