"""Tabela de vitorias a partir do arquivo bruto. Uso: tabela.py bruto [bruto2 ...]: os ultimos substituem os pares repetidos."""
import re, sys
from collections import defaultdict
pares = {}
for arq in sys.argv[1:]:
    novo = defaultdict(lambda: defaultdict(int))
    for l in open(arq):
        m = re.match(r"\./(\w+)-(\w+)-\d+\.txt:PARTIDA (\w+)", l)
        if m: novo[(m[1], m[2])][m[3]] += 1
    pares.update(novo)
nomes = sorted({n for p in pares for n in p})
t = {}
for (a, b), v in pares.items():
    n = sum(v.values()); t[a, b] = 100 * v[a] / n; t[b, a] = 100 * v[b] / n
geral = {a: sum(t[a, b] for b in nomes if (a, b) in t) / max(1, sum((a, b) in t for b in nomes)) for a in nomes}
nomes.sort(key=lambda a: -geral[a])
print(" " * 13 + "GERAL " + " ".join(n[:5].rjust(5) for n in nomes))
for a in nomes: print(a.ljust(13) + f"{geral[a]:5.1f} " + " ".join(("%5.0f" % t[a, b]) if (a, b) in t else "    -" for b in nomes))
print("acima de 65:", ", ".join(f"{a}>{b} {t[a,b]:.0f}" for a, b in sorted(t, key=lambda k: -t[k]) if t[a, b] >= 65))
print("partidas", sum(sum(v.values()) for v in pares.values()))
