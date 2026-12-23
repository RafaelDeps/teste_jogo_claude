#!/usr/bin/env bash
# Monta o Apostador v2 em pronto.blend, com as pecas de tecido ja simuladas (p_*.blend).
# `./gerar.sh casaco saia` simula essas pecas de novo. O pano muda a cada simulacao: confira a foto antes de guardar.
set -e; cd "$(dirname "$0")"
b() { blender -b "$@" 2>&1 | grep -E "Error|Traceback|PECA|PRONTO" || true; }
b --factory-startup -P heroi.py
for p in "$@"; do b heroi.blend -P pano.py -- "$p"; done
b heroi.blend -P junta.py -- calca colete casaco saia manto capuz
b junto.blend -P duro.py
