"""Objetos dos golpes de combo (011). Uso: blender -b --factory-startup -P arte/modelos/efeitos/combos.py -- arte/modelos/efeitos
Sombra: garra que sai do chao (aberta e fechada), punho e braco. Arsenal: chave inglesa e pistola.
Campea: estalo. Sucateiro: motor, gancho e calota. Elementalista: punho de pedra, labareda e redemoinho. Tinta: mao aberta e fechada.
DJ: disco. Entregadora: mochila e rampa. Medica: bisturi, seringa grande e raio.
Maldita: mandibula (013)."""
import math
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "lutadores"))
from corpo import Parte, comecar, salvar  # noqa: E402

comecar()
SOMBRA, MEIO, ACESO = "#120821", "#3a1668", "#7a36d8"


def dedo(p, base, juntas, raio, garra):
    """Dedo ossudo: cada gomo afina, e a garra curva termina."""
    a = base
    for i, b in enumerate(juntas):
        p.tubo(a, b, raio * (1 - 0.14 * i), raio * (0.84 - 0.14 * i), SOMBRA)
        p.bola(a, raio * (1.12 - 0.14 * i), MEIO)
        a = b
    p.ponta(a, garra, raio * 0.72, ACESO)


# Garra do chao: antebraco para cima, origem no chao, palma para -Z. Perto de 1,2 m de altura.
for nome, fecha in (("garra_aberta", 0.0), ("garra_fechada", 1.0)):
    p = Parte(nome)
    p.tubo((0, -0.35, 0.02), (0, 0.5, 0.0), 0.2, 0.12, SOMBRA)
    for i in range(5):
        a = math.tau * i / 5 + 0.3
        p.ponta((0.13 * math.cos(a), 0.02, 0.13 * math.sin(a)), (0.42 * math.cos(a), 0.26 + 0.08 * (i % 2), 0.42 * math.sin(a)), 0.09, MEIO)
    p.bloco((0, 0.66, 0.0), (0.38, 0.36, 0.17), SOMBRA, 0.6)
    p.bloco((0, 0.66, 0.075), (0.27, 0.25, 0.06), MEIO, 0.5)
    for i in range(4):
        x = -0.15 + 0.1 * i
        abre = (i - 1.5) * 0.11
        sobe = 0.03 * (1.5 - abs(i - 1.5))
        if fecha:
            juntas = [(x + abre * 0.3, 0.98 + sobe, -0.12), (x + abre * 0.3, 0.92 + sobe, -0.34)]
            garra = (x + abre * 0.1, 0.62, -0.36)
        else:
            juntas = [(x + abre, 1.02 + sobe, 0.03), (x + abre * 2.0, 1.24 + sobe, -0.07)]
            garra = (x + abre * 2.5, 1.36 + sobe, -0.3)
        dedo(p, (x, 0.82, 0), juntas, 0.062, garra)
    if fecha:
        dedo(p, (0.18, 0.6, -0.02), [(0.28, 0.72, -0.2), (0.17, 0.8, -0.36)], 0.066, (0.0, 0.76, -0.44))
    else:
        dedo(p, (0.18, 0.6, 0), [(0.38, 0.74, -0.03), (0.48, 0.9, -0.12)], 0.066, (0.47, 1.04, -0.28))

# Punho fechado: origem no pulso, soco para -Z, perto de 0,5 m de comprimento.
p = Parte("punho_sombra")
p.bloco((0, 0, -0.2), (0.42, 0.36, 0.34), SOMBRA, 0.6)
p.tubo((0, 0, 0.08), (0, 0, -0.1), 0.17, 0.16, SOMBRA)
for i in range(4):
    x = -0.155 + 0.103 * i
    alto = 0.02 * (1.5 - abs(i - 1.5))
    p.tubo((x, 0.12 + alto, -0.33), (x, -0.03, -0.42), 0.06, 0.058, SOMBRA)
    p.tubo((x, -0.03, -0.42), (x, -0.14, -0.3), 0.056, 0.05, SOMBRA)
    p.ponta((x, 0.15 + alto, -0.36), (x * 1.1, 0.24 + alto, -0.54), 0.05, ACESO)
p.tubo((0.21, 0.02, -0.16), (0.2, -0.13, -0.36), 0.07, 0.06, MEIO)
p.tubo((0.2, -0.13, -0.36), (0.03, -0.16, -0.43), 0.058, 0.045, MEIO)
for i in range(6):
    a = math.tau * i / 6
    p.ponta((0.13 * math.cos(a), 0.13 * math.sin(a), 0.02), (0.31 * math.cos(a), 0.31 * math.sin(a), 0.34), 0.08, MEIO)

# Braco: 1 m de -Z, para esticar. Torcido como fumaca.
p = Parte("braco_sombra")
n = 7
for i in range(n):
    a, b = i / n, (i + 1) / n
    q = lambda t: (0.05 * math.sin(t * 7.0), 0.04 * math.cos(t * 5.0) - 0.04, -t)
    r = lambda t: 0.1 + 0.08 * t + 0.025 * math.sin(t * 11)
    p.tubo(q(a), q(b), r(a), r(b), SOMBRA)
    for k in range(2):
        g = i * 2.1 + k * math.pi
        c = q((a + b) / 2)
        rr = r(a) * 0.85
        p.ponta((c[0] + rr * math.cos(g), c[1] + rr * math.sin(g), c[2]), (c[0] + 2.1 * rr * math.cos(g), c[1] + 2.1 * rr * math.sin(g), c[2] + 0.13), 0.055, MEIO)

METAL, ESCURO, CLARO, COURO = "#8f97a1", "#4a515c", "#c6ccd3", "#7a5232"
AMARELO, LARANJA = "#ffc81a", "#ff7a1a"

# Armas de mao: origem na empunhadura, para -Y, que e para onde o punho aponta.
p = Parte("chave")
p.bloco((0, -0.3, 0), (0.1, 0.86, 0.055), METAL, 0.3)
p.bloco((0, -0.3, 0), (0.045, 0.62, 0.075), LARANJA, 0.3)
p.bloco((0, 0.02, 0), (0.125, 0.3, 0.08), COURO, 0.4)
p.torno((0, 0.2, 0), [(0.05, -0.03), (0.075, -0.02), (0.075, 0.02), (0.05, 0.03)], CLARO, (0, 0, 1))
p.bloco((0, -0.8, 0), (0.26, 0.24, 0.1), METAL, 0.35)
p.bloco((-0.12, -0.98, 0), (0.11, 0.3, 0.1), CLARO, 0.25, (0, 0, -10))
p.bloco((0.12, -0.92, 0), (0.1, 0.2, 0.095), CLARO, 0.25, (0, 0, 12))
p.torno((0.03, -0.76, 0), [(0.03, -0.075), (0.06, -0.07), (0.06, 0.07), (0.03, 0.075)], ESCURO, (0, 0, 1))
for i in range(3):
    p.bloco((0.03, -0.72 + 0.035 * i, 0.055), (0.09, 0.014, 0.02), CLARO, 0.3)

p = Parte("pistola")
p.bloco((0, 0.0, 0.05), (0.075, 0.12, 0.25), COURO, 0.4, (-14, 0, 0))
p.bloco((0, -0.17, -0.09), (0.095, 0.42, 0.12), METAL, 0.25)
p.bloco((0, -0.13, -0.15), (0.06, 0.32, 0.04), AMARELO, 0.3)
p.tubo((0, -0.3, -0.1), (0, -0.44, -0.1), 0.034, 0.034, ESCURO)
p.torno((0, -0.45, -0.1), [(0.034, -0.03), (0.05, -0.02), (0.05, 0.03), (0.03, 0.035)], CLARO)
p.torno((0, -0.1, -0.02), [(0.03, -0.055), (0.06, -0.05), (0.06, 0.05), (0.03, 0.055)], ESCURO, (1, 0, 0))
p.tubo((0, -0.13, 0.05), (0, -0.07, 0.1), 0.012, 0.012, ESCURO)

# --- Campea: estrela de pancada, de frente para -Z, 1 m de raio.
p = Parte("estalo")
for raio, fundo, cor, z in ((1.0, 0.1, "#ff9a1a", 0.05), (0.78, 0.12, "#ffd23a", 0.0), (0.46, 0.14, "#fff6d8", -0.04)):
    pontos = []
    for i in range(22):
        a = math.tau * i / 22
        r = raio * ((1.0 if i % 4 else 0.82) if i % 2 == 0 else 0.56)
        pontos.append((r * math.cos(a), r * math.sin(a)))
    p.placa(pontos, fundo, cor, 0.75, z)

# --- Sucateiro. Motor em V: origem no meio, 1 m de comprimento.
FERRO, FUNDO, FERRUGEM, OLEO = "#6d7480", "#3a3f49", "#a4552a", "#1f2026"
p = Parte("motor")
p.bloco((0, -0.02, 0), (0.5, 0.42, 0.86), FERRO, 0.22)
p.bloco((0, -0.3, 0.02), (0.36, 0.22, 0.7), FUNDO, 0.3)
for lado in (-1, 1):
    p.bloco((0.27 * lado, 0.26, 0), (0.26, 0.24, 0.84), FERRUGEM if lado > 0 else "#c23a24", 0.25, (0, 0, -34 * lado))
    for i in range(4):
        z = -0.3 + 0.2 * i
        p.tubo((0.4 * lado, 0.12, z), (0.53 * lado, -0.08, z), 0.05, 0.045, CLARO)
        p.tubo((0.33 * lado, 0.38, z), (0.38 * lado, 0.5, z), 0.028, 0.02, ESCURO)
    p.tubo((0.53 * lado, -0.1, -0.34), (0.5 * lado, -0.16, 0.5), 0.065, 0.065, CLARO)
p.torno((0, 0.5, 0), [(0.05, -0.2), (0.2, -0.1), (0.27, -0.06), (0.27, 0.06), (0.2, 0.09), (0.05, 0.1)], AMARELO)
p.torno((0, 0.0, -0.47), [(0.06, -0.05), (0.19, -0.04), (0.17, 0.0), (0.19, 0.04), (0.06, 0.05)], ESCURO, (0, 0, 1))
p.torno((0.17, 0.27, -0.47), [(0.04, -0.04), (0.1, -0.03), (0.1, 0.03), (0.04, 0.04)], CLARO, (0, 0, 1))
for i in range(4):
    a = math.tau * i / 4 + 0.4
    p.bloco((0.12 * math.cos(a), 0.12 * math.sin(a), -0.54), (0.2, 0.07, 0.03), CLARO, 0.3, (0, 0, math.degrees(a)))
p.tubo((-0.14, 0.32, 0.4), (0.18, 0.1, 0.48), 0.03, 0.03, OLEO)

# Gancho de guindaste: a ponta do gancho fica na origem, o cabo desce... para o chao, de onde ele sobe.
p = Parte("gancho")
p.bloco((0, -0.52, 0), (0.42, 0.4, 0.24), AMARELO, 0.3)
p.bloco((0, -0.52, 0), (0.44, 0.1, 0.26), OLEO, 0.3)
p.torno((0, -0.42, 0), [(0.04, -0.15), (0.13, -0.14), (0.13, 0.14), (0.04, 0.15)], FERRO, (0, 0, 1))
q = [(0.0, -0.32), (0.0, -0.2), (-0.17, -0.08), (-0.22, 0.12), (-0.1, 0.3), (0.1, 0.32), (0.24, 0.18)]
for i in range(len(q) - 1):
    p.tubo((*q[i], 0), (*q[i + 1], 0), 0.088 - 0.004 * i, 0.084 - 0.004 * i, FERRO)
p.ponta((0.24, 0.18, 0), (0.27, -0.04, 0), 0.07, CLARO)
for i in range(14):
    y = -0.72 - 0.17 * i
    p.torno((0.0, y, 0), [(0.03, -0.09), (0.052, -0.05), (0.052, 0.05), (0.03, 0.09)], ESCURO if i % 2 else FERRO)

# Calota: disco de 0,36 m de raio, de frente para -Z.
p = Parte("calota")
p.torno((0, 0, 0), [(0.05, 0.05), (0.3, 0.03), (0.36, 0.0), (0.35, -0.035), (0.27, -0.03), (0.22, -0.06), (0.05, -0.08)], CLARO, (0, 0, 1))
for i in range(6):
    a = math.tau * i / 6
    p.bloco((0.17 * math.cos(a), 0.17 * math.sin(a), -0.055), (0.2, 0.07, 0.04), FUNDO, 0.35, (0, 0, math.degrees(a)))
p.torno((0, 0, 0), [(0.03, -0.12), (0.09, -0.1), (0.09, -0.04), (0.03, -0.03)], LARANJA, (0, 0, 1))

# --- Elementalista. Punho de pedra: origem no pulso, soco para -Z.
ROCHA, ROCHA_FUNDA, ROCHA_CLARA, LAVA = "#8a6f55", "#54402f", "#b99a74", "#ffae3a"
p = Parte("punho_pedra")
p.cristal((0, -0.02, 0.2), (0, 0.0, -0.44), 0.27, ROCHA, 7, 0.3)
for i in range(4):
    x = -0.18 + 0.12 * i
    p.cristal((x, 0.1, -0.2), (x * 1.08, 0.02, -0.56 + 0.03 * abs(i - 1.5)), 0.095, ROCHA_CLARA if i % 2 else ROCHA, 5, i * 0.9)
p.cristal((0.25, -0.02, -0.08), (0.06, -0.17, -0.46), 0.09, ROCHA, 5, 0.5)
for i in range(7):
    a = math.tau * i / 7 + 0.2
    p.cristal((0.19 * math.cos(a), 0.19 * math.sin(a), 0.0), (0.38 * math.cos(a), 0.38 * math.sin(a), 0.3 + 0.07 * (i % 3)), 0.1, ROCHA_FUNDA if i % 2 else ROCHA_CLARA, 5, i * 1.3)
for i in range(3):
    a = 0.9 + 1.0 * i
    p.tubo((0.23 * math.cos(a), 0.23 * math.sin(a), 0.1), (0.2 * math.cos(a + 0.3), 0.2 * math.sin(a + 0.3), -0.26), 0.022, 0.012, LAVA, 0.9)

# Labareda: nasce na origem e corre para +Z, atras de um soco. 1 m.
p = Parte("labareda")
for i in range(9):
    a = i * 2.4
    r = 0.13 + 0.05 * (i % 3)
    p.ponta((r * math.cos(a), r * math.sin(a), -0.12), (1.7 * r * math.cos(a + 0.5), 1.7 * r * math.sin(a + 0.5) + 0.1, 0.5 + 0.17 * (i % 4)), 0.13, ("#d92c08", "#ff5208", "#ff8410")[i % 3], 0.4)
p.bola((0, 0, -0.12), (0.24, 0.24, 0.28), "#ff9a1c", 0.45)
p.ponta((0, 0, -0.05), (0, 0.05, 0.6), 0.2, "#ffd24a", 0.6)

# Redemoinho: fitas em espiral, 2,4 m de alto, origem no chao.
p = Parte("redemoinho")
for fita in range(4):
    antes = None
    for i in range(27):
        u = i / 26
        a = fita * math.tau / 4 + u * 7.2
        r = 0.3 + 0.5 * u + 0.08 * math.sin(u * 9 + fita)
        c = (r * math.cos(a), 2.4 * u, r * math.sin(a))
        if antes:
            g = 0.055 * math.sin(math.pi * u) + 0.008
            p.tubo(antes, c, g, g, "#eafcff" if fita % 2 else "#a9dcec", 0.55, meias=2)
        antes = c

# --- Tinta. A cor vem do jogo: aqui so a forma. Origem no pulso, dedos para +Y, palma para -Z, perto de 1 m.
BRANCO = "#ffffff"
for nome, fecha in (("mao_tinta", 0.0), ("mao_tinta_fechada", 1.0)):
    p = Parte(nome)
    p.tubo((0, -0.4, 0.0), (0, 0.08, 0.0), 0.12, 0.17, BRANCO)
    p.bloco((0, 0.32, 0), (0.52, 0.5, 0.22), BRANCO, 0.75)
    for i in range(4):
        x = -0.2 + 0.133 * i
        longe = (0.36, 0.44, 0.42, 0.32)[i]
        abre = (i - 1.5) * 0.09
        if fecha:
            meio, fim = (x, 0.62, -0.16), (x * 0.8, 0.4, -0.36)
        else:
            meio, fim = (x + abre, 0.56 + longe * 0.55, -0.02), (x + abre * 1.8, 0.56 + longe, -0.08)
        p.tubo((x, 0.52, 0), meio, 0.082, 0.075, BRANCO)
        p.tubo(meio, fim, 0.075, 0.07, BRANCO)
    if fecha:
        p.tubo((0.24, 0.2, -0.04), (0.28, 0.36, -0.26), 0.085, 0.08, BRANCO)
        p.tubo((0.28, 0.36, -0.26), (0.06, 0.44, -0.4), 0.078, 0.07, BRANCO)
    else:
        p.tubo((0.22, 0.18, 0), (0.42, 0.36, -0.05), 0.09, 0.08, BRANCO)
        p.tubo((0.42, 0.36, -0.05), (0.5, 0.54, -0.1), 0.08, 0.068, BRANCO)
    # Pingos que escorrem.
    for x, y, d in ((-0.21, 0.12, 0.3), (-0.06, 0.02, 0.42), (0.1, 0.05, 0.24), (0.24, 0.14, 0.36)):
        p.tubo((x, y, -0.06), (x, y - d, -0.06), 0.045, 0.03, BRANCO)
        p.bola((x, y - d, -0.06), 0.052, BRANCO)

# --- DJ. Disco: 0,5 m de raio, de pe no plano XY.
p = Parte("disco")
p.torno((0, 0, 0), [(0.03, -0.014), (0.485, -0.014), (0.5, 0.0), (0.485, 0.014), (0.03, 0.014)], "#17141f", (0, 0, 1))
for r in (0.26, 0.34, 0.42):
    p.torno((0, 0, 0), [(r, -0.019), (r + 0.012, -0.019), (r + 0.012, 0.019), (r, 0.019)], "#4b3f66", (0, 0, 1))
p.torno((0, 0, 0), [(0.03, -0.022), (0.17, -0.022), (0.17, 0.022), (0.03, 0.022)], "#ff3394", (0, 0, 1), 0.7)
p.torno((0, 0, 0), [(0.47, -0.018), (0.505, 0.0), (0.47, 0.018)], "#29ebd6", (0, 0, 1), 0.85)
for a in (0.5, 3.6):
    p.bloco((0.33 * math.cos(a), 0.33 * math.sin(a), 0), (0.24, 0.05, 0.042), "#29ebd6", 0.4, (0, 0, math.degrees(a)), 0.8)

# --- Entregadora. Mochila de entrega: alca na origem, caixa para -Y.
p = Parte("mochila")
p.bloco((0, -0.42, 0), (0.62, 0.62, 0.44), "#ff6a1e", 0.2)
p.bloco((0, -0.13, 0), (0.64, 0.07, 0.46), "#26242c", 0.25)
p.bloco((0, -0.7, 0), (0.64, 0.07, 0.46), "#26242c", 0.25)
p.bloco((0, -0.42, -0.22), (0.4, 0.26, 0.03), "#b8ff24", 0.25, brilho=0.7)
p.placa([(-0.12, -0.48), (0.02, -0.48), (0.02, -0.52), (0.14, -0.42), (0.02, -0.32), (0.02, -0.36), (-0.12, -0.36)], 0.03, "#26242c", 0.0, -0.24)
p.tubo((-0.14, -0.1, 0), (0, 0.03, 0), 0.03, 0.03, "#26242c")
p.tubo((0, 0.03, 0), (0.14, -0.1, 0), 0.03, 0.03, "#26242c")

# Rampa de luz: sobe para -Z, 1,7 m de comprido e 1,2 de alto, curva.
p = Parte("rampa")
curva = [(-1.7 * u, 1.2 * u ** 1.9) for u in [i / 10 for i in range(11)]]
for i in range(10):
    (za, ya), (zb, yb) = curva[i], curva[i + 1]
    for x, cor, r in ((-0.42, "#b8ff24", 0.045), (0.42, "#b8ff24", 0.045)):
        p.tubo((x, ya + 0.04, za), (x, yb + 0.04, zb), r, r, cor, 0.95, meias=2)
    p.tubo((-0.4, ya + 0.02, za), (0.4, ya + 0.02, za), 0.022, 0.022, "#ff7a1a" if i % 2 else "#eaff9a", 0.9, meias=2)
p.tubo((-0.42, 1.22, -1.7), (0.42, 1.22, -1.7), 0.045, 0.045, "#eaff9a", 0.95)

# --- Medica. Bisturi: cabo na origem, lamina para -Z, do tamanho de aparecer na luta.
p = Parte("bisturi")
p.bloco((0, 0, 0.02), (0.045, 0.06, 0.4), CLARO, 0.35)
p.bloco((0, 0, 0.08), (0.055, 0.07, 0.2), "#1fc98a", 0.35)
p.tubo((0, 0.0, -0.16), (0, 0.0, -0.24), 0.026, 0.022, ESCURO)
p.placa([(0.2, 0.02), (0.42, 0.045), (0.6, 0.0), (0.5, -0.055), (0.32, -0.075), (0.2, -0.035)], 0.016, "#eafff6", 0.35)
quina = p.verts[-12:]
for v in quina:
    v.x, v.z = v.z, -v.x

# Seringa grande: a agulha sobe para +Y, origem no embolo de baixo. 2 m.
VIDRO, REMEDIO = "#cfeee2", "#18d08c"
p = Parte("seringa_grande")
p.torno((0, 0.0, 0), [(0.05, -0.04), (0.2, -0.03), (0.2, 0.03), (0.05, 0.04)], CLARO)
p.tubo((0, 0.03, 0), (0, 0.4, 0), 0.05, 0.05, ESCURO)
p.torno((0, 0.42, 0), [(0.1, -0.03), (0.28, -0.03), (0.28, 0.03), (0.1, 0.03)], CLARO)
p.torno((0, 0.86, 0), [(0.1, -0.42), (0.19, -0.42), (0.19, 0.38), (0.1, 0.44)], REMEDIO, brilho=0.45)
for i in range(5):
    p.torno((0, 0.56 + 0.15 * i, 0), [(0.18, -0.012), (0.198, -0.012), (0.198, 0.012), (0.18, 0.012)], VIDRO)
p.torno((0, 1.33, 0), [(0.05, -0.05), (0.12, -0.04), (0.07, 0.06), (0.03, 0.1)], ESCURO)
p.ponta((0, 1.4, 0), (0, 2.05, 0), 0.045, "#f4ffff", 0.3)

# Raio: 1 m para -Z, em zigue-zague, com as pontas finas. Dois, cruzados.
p = Parte("raio")
zigue = [(0.0, 0.0), (0.16, 0.13), (0.24, -0.1), (0.46, 0.17), (0.56, -0.12), (0.78, 0.12), (1.0, 0.0)]
largo = [0.02, 0.055, 0.07, 0.075, 0.07, 0.05, 0.0]
for vira, cor, k in ((0.0, "#3df0a4", 1.0), (math.pi / 2, "#ffe05a", 0.8)):
    antes = len(p.verts)
    p.placa([(u, v * k + g) for (u, v), g in zip(zigue, largo)] + [(u, v * k - g) for (u, v), g in reversed(list(zip(zigue, largo))[:-1])], 0.03, cor, 0.7)
    for v in p.verts[antes:]:
        v.x, v.y, v.z = v.y * math.cos(vira) - v.z * math.sin(vira), v.y * math.sin(vira) + v.z * math.cos(vira), -v.x

# Meia mandibula: arco de raio 1 do lado de -Z, dentes para cima. Duas, giradas em X, fecham como armadilha.
GENGIVA, OSSO, BRASA_VIVA = "#6a1420", "#eadcb8", "#ff5a14"
p = Parte("mandibula")
VOLTAS = 14
arcada = [(math.cos(math.pi * i / VOLTAS), 0.0, -math.sin(math.pi * i / VOLTAS)) for i in range(VOLTAS + 1)]
for i in range(VOLTAS):
    grosso = 0.055 + 0.015 * (i % 2)
    p.tubo(arcada[i], arcada[i + 1], grosso, 0.055 + 0.015 * ((i + 1) % 2), GENGIVA)
    # Racha acesa por fora da gengiva.
    if i % 2:
        a, b = (tuple(c * 1.05 for c in arcada[i + k]) for k in (0, 1))
        p.tubo((a[0], 0.02, a[2]), (b[0], -0.035, b[2]), 0.02, 0.012, BRASA_VIVA, 0.8)
for i in range(9):
    a = math.pi * (i + 0.5) / 9
    x, z = math.cos(a), -math.sin(a)
    alto = (0.66 if i % 2 == 0 else 0.44) * (0.8 + 0.2 * math.sin(a))
    dentro = 0.52 if i % 2 == 0 else 0.68
    p.ponta((x, 0.02, z), (x * dentro, alto, z * dentro), 0.13 if i % 2 == 0 else 0.095, OSSO)
    p.torno((x, 0.05, z), [(0.03, -0.04), (0.125 if i % 2 == 0 else 0.1, -0.02), (0.1 if i % 2 == 0 else 0.08, 0.06), (0.02, 0.07)], GENGIVA)

salvar("combos")
