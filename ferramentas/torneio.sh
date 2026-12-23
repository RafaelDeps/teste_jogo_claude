#!/usr/bin/env bash
# Torneio entre bots, em processos paralelos. Mostra vitorias, duracao dos rounds e de onde vem o dano.
# Uso: ferramentas/torneio.sh [lutas por confronto, 300] [nivel, medio] [so confrontos com este lutador]
# Resultado igual para a mesma semente: ao mexer num lutador, so os confrontos dele mudam.
set -euo pipefail
cd "$(dirname "$0")/.."
lutas="${1:-300}"
nivel="${2:-medio}"
so="${3:-}"
pedaco=20
processos=$(($(nproc) - 1))
saida="$(mktemp -d)"
trap 'rm -rf "$saida"' EXIT
godot --headless --path . --import >/dev/null 2>&1
for par in "elementos tinta" "elementos arsenal" "tinta arsenal"; do
	[[ "$par" == *"$so"* ]] || continue
	for ((i = 0; i < lutas; i += pedaco)); do
		echo "$par $nivel $i $((lutas - i < pedaco ? lutas - i : pedaco))"
	done
done | xargs -P "$processos" -L 1 bash -c 'godot --headless --path . -s ferramentas/torneio.gd -- "$0" "$@" >"'"$saida"'/$0-$1-$3.txt" 2>&1' || true
python3 -I ferramentas/torneio_resumo.py "$saida" "$lutas" "$so"
