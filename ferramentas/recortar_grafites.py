"""Tira o fundo branco das artes de grafite (so o que encosta na borda) e reduz para a arena.
Uso: blender -b --factory-startup -P ferramentas/recortar_grafites.py -- pasta_de_saida arte1.png arte2.png ..."""
import os
import sys

import bpy
import numpy as np

LADO = 512
saida, *artes = sys.argv[sys.argv.index("--") + 1:]
for arte in artes:
    img = bpy.data.images.load(os.path.abspath(arte))
    img.scale(LADO, LADO)  # as artes ja vem quadradas
    p = np.array(img.pixels[:], dtype=np.float32).reshape(LADO, LADO, 4)
    menor, maior = p[..., :3].min(axis=2), p[..., :3].max(axis=2)
    # Branco, ou o cinza sem cor da sombra que as artes de adesivo trazem em volta.
    claro = (menor > 0.9) | ((menor > 0.65) & (maior - menor < 0.05))
    fora = np.zeros_like(claro)
    fora[0], fora[-1], fora[:, 0], fora[:, -1] = claro[0], claro[-1], claro[:, 0], claro[:, -1]
    while True:
        novo = fora.copy()
        novo[1:] |= fora[:-1]
        novo[:-1] |= fora[1:]
        novo[:, 1:] |= fora[:, :-1]
        novo[:, :-1] |= fora[:, 1:]
        novo &= claro
        if (novo == fora).all():
            break
        fora = novo
    # A borda meio branca que sobra vira transparencia aos poucos.
    perto = fora.copy()
    for eixo, passo in ((0, 1), (0, -1), (1, 1), (1, -1)):
        perto |= np.roll(fora, passo, axis=eixo)
    p[..., 3] = np.where(fora, 0, np.where(perto, 1 - p[..., :3].min(axis=2), 1))
    # Apara pela pintura, num quadrado, para a arte encher o painel.
    ys, xs = np.nonzero(p[..., 3] > 0.5)
    meio = max(np.ptp(ys), np.ptp(xs)) // 2 + 4
    cy, cx = (ys.min() + ys.max()) // 2, (xs.min() + xs.max()) // 2
    folga = np.pad(p, ((LADO, LADO), (LADO, LADO), (0, 0)))
    p = folga[cy - meio + LADO:cy + meio + LADO, cx - meio + LADO:cx + meio + LADO]
    fim = bpy.data.images.new("fim", p.shape[1], p.shape[0], alpha=True)
    fim.pixels = p.ravel().tolist()
    fim.filepath_raw = os.path.join(os.path.abspath(saida), os.path.splitext(os.path.basename(arte))[0] + ".png")
    fim.file_format = "PNG"
    fim.save()
    print(os.path.basename(arte), f"{(p[..., 3] > 0.5).mean():.0%} pintado")
