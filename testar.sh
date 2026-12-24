#!/usr/bin/env bash
# Roda os testes do jogo sem abrir janela, um processo por arquivo, em paralelo.
# Uso: ./testar.sh [pasta ou arquivo de teste]
set -uo pipefail
cd "$(dirname "$0")"
alvo="${1:-testes}"
saida="$(mktemp -d)"
trap 'rm -rf "$saida"' EXIT
godot --headless --path . --import >"$saida/import.txt" 2>&1
export saida
rodar() {
	nome="$(basename "$1" .gd)"
	godot --headless --path . -s -d --remote-debug tcp://127.0.0.1:0 \
		res://addons/gdUnit4/bin/GdUnitCmdTool.gd --ignoreHeadlessMode -c -rd "res://reports/$nome" -rc 1 \
		-a "res://$1" >"$saida/$nome.txt" 2>&1
	echo $? >"$saida/$nome.codigo"
}
export -f rodar
find "$alvo" -name 'test_*.gd' | sort | xargs -P "$(($(nproc) > 4 ? $(nproc) - 2 : 2))" -I{} bash -c 'rodar {}'
ruim=0
for codigo in "$saida"/*.codigo; do
	nome="$(basename "$codigo" .codigo)"
	# Erro de script no meio de um teste nao derruba o teste: conta como falha aqui.
	if [ "$(cat "$codigo")" != 0 ] || grep -aq "SCRIPT ERROR" "$saida/$nome.txt"; then
		ruim=1
		echo "== $nome"
		sed 's/\x1b\[[0-9;]*m//g' "$saida/$nome.txt" | grep -aE 'FAILED +|Expecting|but was|SCRIPT ERROR|DURACAO|at .*test_|^ *[-0-9(]' | grep -avE 'Statistics|----|^ +\[[0-9]+\] ' | head -50
	fi
done
grep -ah DURACAO "$saida"/test_*.txt
total=$(sed 's/\x1b\[[0-9;]*m//g' "$saida"/test_*.txt | grep -a 'Overall Summary' | grep -oE '[0-9]+ test cases' | awk '{s+=$1} END {print s+0}')
# Teste com `test_parameters` conta uma vez por linha de parametros.
escritos=$(find "$alvo" -name 'test_*.gd' -exec grep -h '^func test_' {} + | awk '{n+=1} /test_parameters/ {n+=gsub(/\], *\[/,"")} END {print n+0}')
echo "Total: $total testes rodados de $escritos escritos"
[ "$total" = "$escritos" ] || { echo "FALTOU RODAR TESTE"; ruim=1; }
[ $ruim = 0 ] && echo "TUDO PASSOU" || echo "HOUVE FALHA"
exit $ruim
