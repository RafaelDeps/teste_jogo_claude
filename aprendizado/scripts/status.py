"""Muda vida, velocidade, dano e dash de lutadores. Uso: python3 -I status.py id,vida,velocidade,dano,dash [outro...]"""
import re, sys
from pathlib import Path
DADOS = Path(__file__).resolve().parents[2] / "dados/lutadores"
for a in sys.argv[1:]:
    nome, *valores = a.split(",")
    if len(valores) != 4: raise SystemExit("faltam valores: " + a)
    p = DADOS / (nome + ".tres"); s = p.read_text()
    for k, x in zip(("vida", "velocidade", "dano", "dash"), valores):
        s, n = re.subn(rf"(?m)^fator_{k} = .*$", f"fator_{k} = {float(x)}", s)
        if n != 1: raise SystemExit(f"{nome}: fator_{k} nao esta no arquivo")
    p.write_text(s)
