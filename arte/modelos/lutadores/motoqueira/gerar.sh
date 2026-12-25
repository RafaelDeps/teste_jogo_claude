#!/usr/bin/env bash
# Refaz a Motoqueira inteira, do corpo ao jogo (perto de 6 min). Depois: godot --headless --path . --import
set -e; cd "$(dirname "$0")"; b="blender -b --factory-startup"
$b -P heroi.py
for p in calca regata jaqueta perneira bota; do $b -P pano.py -- $p & done; wait
$b -P duro.py
$b -P cara.py -- novo
blender -b novo.blend -P leve.py
$b -P moto.py
