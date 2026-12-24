"""Diferenca entre fotos de mesmo nome em duas pastas. Uso: python3 -I cmpfotos.py pasta_a pasta_b"""
import sys
from pathlib import Path
from PIL import Image, ImageChops, ImageStat
a, b = map(Path, sys.argv[1:3])
for f in sorted(a.glob("*.png")):
    if not (b / f.name).exists(): print(f"{f.name}: falta em {b}"); continue
    d = ImageChops.difference(Image.open(f).convert("RGB"), Image.open(b / f.name).convert("RGB")).convert("L")
    h = d.histogram()
    print(f"{f.name:32s} media {ImageStat.Stat(d).mean[0]:.2f}  pontos bem diferentes {100 * sum(h[25:]) / sum(h):.2f}%")
