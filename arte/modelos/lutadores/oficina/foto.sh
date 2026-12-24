#!/usr/bin/env bash
# Foto pintada: foto.sh arquivo.blend saida.png largura altura x,y,z alcance angulos [amostras]
blender -b "$1" -P "$(dirname "$0")/pintura.py" -- "${@:2}" 2>&1 | grep -E "Error|Traceback|line " || true
