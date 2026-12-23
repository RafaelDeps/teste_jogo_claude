#!/usr/bin/env bash
# Torneio entre bots, em processos paralelos. Mostra vitorias, duracao dos rounds e de onde vem o dano.
# Uso: ferramentas/torneio.sh [lutas por confronto, 300] [nivel, medio]
set -euo pipefail
cd "$(dirname "$0")/.."
lutas="${1:-300}"
nivel="${2:-medio}"
pedaco=$(((lutas + 2) / 3))
saida="$(mktemp -d)"
trap 'rm -rf "$saida"' EXIT
godot --headless --path . --import >/dev/null 2>&1
for par in "elementos tinta" "elementos arsenal" "tinta arsenal"; do
	for i in 0 1 2; do
		echo "$par $nivel $((i * pedaco)) $pedaco"
	done
done | xargs -P 9 -L 1 bash -c 'godot --headless --path . -s ferramentas/torneio.gd -- "$0" "$@" >"'"$saida"'/$0-$1-$3.txt" 2>&1' 2>/dev/null || true
python3 -I ferramentas/torneio_resumo.py "$saida" "$lutas"
