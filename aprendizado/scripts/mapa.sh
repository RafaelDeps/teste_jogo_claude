#!/usr/bin/env bash
# Gera, importa e fotografa um mapa em build/cap. Uso: mapa.sh nome
cd "$(dirname "$0")/../.." || exit 1
blender -b --factory-startup -P "arte/modelos/mapas/${1:?diga o mapa}.py" 2>&1 | grep -E "Error|MAPA|line"
timeout 150 godot --headless --path . --import 2>&1 | grep -E "ERROR|error" | head
timeout 40 godot --path . --disable-vsync --windowed --resolution 960x540 -s ferramentas/ver_mapa.gd -- "$1" build/cap 2>&1 | grep -E "ERROR|rror|at:" | head
