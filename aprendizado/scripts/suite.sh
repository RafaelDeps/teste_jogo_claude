#!/usr/bin/env bash
# Todos os testes, em partes ao mesmo tempo. O detalhe de cada parte fica em build/testes/. Uso: suite.sh
cd "$(dirname "$0")/../.." || exit 1
o=build/testes; mkdir -p "$o"; ruim=0; partes="regras visao bot telas entrada test_ambiente"
for d in $partes; do a="testes/$d"; [ -d "$a" ] || a="$a.gd"; ./testar.sh "$a" > "$o/$d.txt" 2>&1 & done; wait
for d in $partes; do
	f="$o/$d.txt"; grep -E "FAILED|SCRIPT ERROR|FALTOU" "$f" | cut -c1-220 | head -20
	echo "$d: $(grep '^Total' "$f") $(tail -1 "$f")"; [ "$(tail -1 "$f")" = "TUDO PASSOU" ] || ruim=1
done
exit $ruim
