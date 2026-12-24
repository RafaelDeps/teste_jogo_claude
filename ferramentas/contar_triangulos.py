#!/usr/bin/env python3
"""Conta os triangulos dos modelos do jogo contra os limites de specs/009-otimizacao/data-model.md.
Uso: python3 -I ferramentas/contar_triangulos.py"""
import json
import struct
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent / "arte/modelos"
LUTADOR, ARMAS = 32000, 4000
LIMITES = {"efeitos/feras": 40000, "efeitos/efeitos": 14000, "mapas/parque": 25000, "mapas/drive_in": 25000, "mapas/porto": 25000,
           "mapas/telhados_japao": 25000, "mapas/telhados_cidade": 17000}


def contar(caminho):
    dados = caminho.read_bytes()
    j = json.loads(dados[20:20 + struct.unpack("<I", dados[12:16])[0]])
    return sum(j["accessors"][p["indices"]]["count"] // 3 for m in j.get("meshes", []) for p in m["primitives"])


def linha(nome, n, limite):
    print(f"{nome:28s} {n:7d} de {limite:6d}  {'ok' if n <= limite else 'PASSOU'}")
    return n <= limite


tudo = True
for corpo in sorted((RAIZ / "lutadores").glob("*.glb")):
    if corpo.stem.endswith("_armas"):
        continue
    armas = corpo.with_name(corpo.stem + "_armas.glb")
    a = contar(armas) if armas.exists() else 0
    tudo &= linha(corpo.stem, contar(corpo) + a, LUTADOR)
    if a:
        tudo &= linha("  armas", a, ARMAS)
for nome, limite in LIMITES.items():
    tudo &= linha(nome, contar(RAIZ / (nome + ".glb")), limite)
raise SystemExit(0 if tudo else 1)
