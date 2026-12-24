#!/usr/bin/env bash
# Partidas de bots em cada formato, em processos paralelos.
# Uso: ferramentas/torneio_grupo.sh [partidas por formato, 60] [mapa, - para o coliseu] [so este formato]
set -euo pipefail
cd "$(dirname "$0")/.."
partidas="${1:-60}"
mapa="${2:--}"
so="${3:-}"
pedaco=5
saida="$(mktemp -d)"
trap 'rm -rf "$saida"' EXIT
godot --headless --path . --import >/dev/null 2>&1
for f in duelo todos 2x2 1x3 1x2; do
	[ -z "$so" ] || [ "$so" = "$f" ] || continue
	for ((i = 0; i < partidas; i += pedaco)); do echo "$f $mapa $i $pedaco"; done
done | xargs -P "$(($(nproc) - 1))" -L 1 bash -c 'godot --headless --path . -s ferramentas/torneio_grupo.gd -- "$0" "$@" >"'"$saida"'/$0-$2.txt" 2>&1' || true
cat "$saida"/*.txt | grep -E "PARADO|SCRIPT ERROR|at: " | sort | uniq -c | sort -rn | head -12 || true
python3 -I - "$saida" <<'P'
import glob, re, sys, collections
f = collections.defaultdict(list)
for a in glob.glob(sys.argv[1] + "/*.txt"):
    for l in open(a, errors="replace"):
        if l.startswith("GRUPO"):
            p = l.split(); f[p[1]].append({k: int(v) for k, v in (x.split("=") for x in p[3:])})
for n, ps in f.items():
    v = collections.Counter(p["vencedor"] for p in ps); t = len(ps); s = sum(p["segundos"] for p in ps)
    print(f"{n:6} {t} partidas | vence cada time: " + " ".join(f"{k}:{100*v[k]/t:.0f}%" for k in sorted(v)) + f" | {s/t:.0f} s por partida, round {s/max(1,sum(p['rounds'] for p in ps)):.0f} s | quedas {sum(p['quedas'] for p in ps)/s*60:.2f} por minuto, sozinhos {sum(p['tropecos'] for p in ps)/s*60:.2f} | parados {sum(p['parados'] for p in ps)} fora {sum(p['fora'] for p in ps)} sem fim {sum(p['preso'] for p in ps)}")
P
