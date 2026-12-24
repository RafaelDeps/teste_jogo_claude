"""Junta as saidas de torneio.gd. Sai com erro se alguma meta falhar ou se faltar partida."""
import collections
import math
import pathlib
import sys

pasta, lutas, so = pathlib.Path(sys.argv[1]), int(sys.argv[2]), sys.argv[3]
ruim = False
dano = collections.Counter()
rounds_de = collections.Counter()
vitorias, lutou = collections.Counter(), collections.Counter()
for par in sorted({a.name.rsplit("-", 1)[0] for a in pasta.glob("*.txt")}):
    if so not in par:
        continue
    a, b = par.split("-")
    ganhou, rounds = collections.Counter(), []
    for arq in sorted(pasta.glob(par + "-*.txt")):
        for linha in arq.read_text(errors="replace").splitlines():
            if "ERROR" in linha:
                print("ERRO:", linha[:160])
                ruim = True
            if not linha.startswith("PARTIDA "):
                continue
            _, quem, tempos, partes = (linha.split(" ") + [""])[:4]
            ganhou[quem] += 1
            rounds += [float(t) for t in tempos.split(",") if t]
            for parte in filter(None, partes.split(",")):
                chave, valor = parte.split("=")
                dano[chave] += int(valor)
    n = sum(ganhou.values())
    if n < lutas:
        print(f"FALTOU: {par} jogou {n} de {lutas}")
        ruim = True
        continue
    taxa = 100 * ganhou[a] / n
    erro = 196 * math.sqrt(0.25 / n)
    media = sum(rounds) / len(rounds)
    rounds_de[a] += len(rounds)
    rounds_de[b] += len(rounds)
    bom = max(taxa, 100 - taxa) <= 60 and 30 <= media <= 75
    ruim |= not bom
    vitorias[a] += ganhou[a]
    vitorias[b] += ganhou[b]
    lutou[a] += n
    lutou[b] += n
    print(f"{a} {taxa:.0f}% x {100 - taxa:.0f}% {b} (±{erro:.0f}) em {n} | round medio {media:.1f} s | {'ok' if bom else 'FORA DA META'}")
for quem in rounds_de:
    itens = sorted(((v / max(1, rounds_de[quem]), k.split(":")[1]) for k, v in dano.items() if k.startswith(quem + ":")), reverse=True)
    print(f"{quem} vence {100 * vitorias[quem] / max(1, lutou[quem]):.0f}%: {sum(v for v, _ in itens):.0f} por round | " + ", ".join(f"{k} {v:.0f}" for v, k in itens))
sys.exit(ruim)
