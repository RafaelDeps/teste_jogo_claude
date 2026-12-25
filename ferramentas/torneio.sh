#!/usr/bin/env bash
# Torneio entre bots, em processos paralelos. Mostra vitorias, duracao dos rounds e de onde vem o dano.
# Uso: ferramentas/torneio.sh [lutas por confronto, 300] [nivel, medio] [so confrontos com este lutador] [arquivo]
# Com um arquivo no fim, guarda nele cada partida, sempre na mesma ordem, para comparar depois com diff.
# Resultado igual para a mesma semente: ao mexer num lutador, so os confrontos dele mudam.
set -euo pipefail
cd "$(dirname "$0")/.."
lutas="${1:-300}"
nivel="${2:-medio}"
so="${3:-}"
bruto="${4:-}"
pedaco=20
processos=$(($(nproc) - 1))
saida="$(mktemp -d)"
trap 'rm -rf "$saida"' EXIT
godot --headless --path . --import >/dev/null 2>&1
# Os pares do comeco ficam na ordem em que nasceram, para o arquivo guardado continuar comparavel.
pares=("elementos tinta" "elementos arsenal" "tinta arsenal" "elementos apostador" "tinta apostador" "arsenal apostador")
antes=(elementos tinta arsenal apostador)
for novo in invocadora dj ronin campea entregadora medica sucateiro capoeirista maldita motoqueira vocalista; do
	[ -f "dados/lutadores/$novo.tres" ] || continue
	for a in "${antes[@]}"; do pares+=("$a $novo"); done
	antes+=("$novo")
done
for par in "${pares[@]}"; do
	[[ "$par" == *"$so"* ]] || continue
	for ((i = 0; i < lutas; i += pedaco)); do
		echo "$par $nivel $i $((lutas - i < pedaco ? lutas - i : pedaco))"
	done
done | xargs -P "$processos" -L 1 bash -c 'godot --headless --path . -s ferramentas/torneio.gd -- "$0" "$@" >"'"$saida"'/$0-$1-$3.txt" 2>&1' || true
if [ -n "$bruto" ]; then
	(cd "$saida" && find . -name '*.txt' | sort -V | xargs grep -H '^PARTIDA') >"$bruto"
fi
python3 -I ferramentas/torneio_resumo.py "$saida" "$lutas" "$so"
