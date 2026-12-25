#!/usr/bin/env bash
# 021: ../oficina/rosto.sh poe o rosto do retrato (desenho/), cabelo_novo.py troca o cabelo e grava desenho.blend, ../oficina/veste.sh pinta a roupa e roda leve.py em cima dele.
# Monta a Invocadora em pronto.blend, com os panos ja prontos (p_*.blend). `./gerar.sh calca casaco` refaz esses panos.
# Depois, `blender -b --factory-startup -P cara.py -- novo` põe a cabeça e a pintura do estilo novo (novo.blend, 014) e
# `blender -b novo.blend -P leve.py` faz a versao do jogo (../invocadora.glb, ../invocadora_armas.glb e as texturas).
# Usa ../apostador_v2/heroi.blend (pesos) e ../tinta_v2/corpo.blend (rosto): se faltarem, rode antes o gerar.sh de la.
# As feras saem de ../../efeitos/feras.py.
set -eo pipefail; cd "$(dirname "$0")"
b() { local s; s=$(blender -b "$@" 2>&1) || { echo "$s" >&2; exit 1; }; if grep -qE "Error:|Traceback" <<<"$s"; then echo "$s" >&2; exit 1; fi; grep -E "PECA|PRONTO" <<<"$s" || true; }
b --factory-startup -P heroi.py
b --factory-startup -P rosto.py
for p in "$@"; do b heroi.blend -P pano.py -- "$p"; done
b --factory-startup -P duro.py
