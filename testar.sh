#!/usr/bin/env bash
# Roda os testes do jogo sem abrir janela. Uso: ./testar.sh [pasta ou arquivo de teste]
set -euo pipefail
cd "$(dirname "$0")"
godot --headless --path . --import >/dev/null 2>&1 || true
exec godot --headless --path . -s -d --remote-debug tcp://127.0.0.1:0 \
	res://addons/gdUnit4/bin/GdUnitCmdTool.gd --ignoreHeadlessMode -a "res://${1:-testes}"
