#!/usr/bin/env bash
# Refaz o pronto.blend de um lutador e fotografa corpo e rosto em build/. Uso: monta.sh id [angulos do corpo] [angulos do rosto]
r="$(cd "$(dirname "$0")/../.." && pwd)"; cd "$r/arte/modelos/lutadores/${1:?diga o lutador}" || exit 1; mkdir -p "$r/build"
blender -b --factory-startup -P duro.py 2>&1 | grep -E "Error|line |PRONTO"
foto() { blender -b pronto.blend -P ../oficina/pintura.py -- "$@" 16 2>&1 | grep -E "Error|line "; }
foto "$r/build/$1_corpo.png" 460 860 0,0,1.02 2.3 "${2:-0,35,145}" & foto "$r/build/$1_rosto.png" 640 700 0,-.05,1.63 .52 "${3:-0,40}" & wait
