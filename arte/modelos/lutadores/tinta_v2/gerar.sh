#!/usr/bin/env bash
# Monta a Tinta v2 em pronto.blend, com as pecas de tecido ja simuladas (p_*.blend).
# `./gerar.sh fraque cauda` simula essas pecas de novo (calca, regata, fraque, cauda; a cauda depende da calca).
# Depois, `blender -b --factory-startup -P rosto_desenho.py` leva o rosto do desenho para a cabeca (desenho.blend, 021) e
# `blender -b desenho.blend -P leve.py` faz a versao do jogo (../tinta.glb e as texturas), com as pinturas da pasta desenho/.
# O cara.py (014) foi recusado e nao entra mais.
# O heroi.py copia os pesos de ../apostador_v2/heroi.blend: rode antes o gerar.sh de la se o arquivo nao existir.
set -eo pipefail; cd "$(dirname "$0")"
b() { local s; s=$(blender -b "$@" 2>&1) || { echo "$s" >&2; exit 1; }; if grep -qE "Error:|Traceback" <<<"$s"; then echo "$s" >&2; exit 1; fi; grep -E "PECA|PRONTO" <<<"$s" || true; }
b --factory-startup -P heroi.py
b --factory-startup -P rosto.py
for p in "$@"; do b heroi.blend -P pano.py -- "$p"; done
b --factory-startup -P duro.py
