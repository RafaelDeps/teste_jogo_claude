#!/usr/bin/env bash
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
