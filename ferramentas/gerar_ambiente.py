"""Som de fundo de cada mapa, em volta sem emenda, e o da queda no vao. Usa as receitas de gerar_sons.py.
Uso: blender -b --factory-startup -P ferramentas/gerar_ambiente.py -- arte/sons"""
import os
import sys

aqui = os.path.dirname(os.path.abspath(__file__))
exec(open(os.path.join(aqui, "gerar_sons.py")).read().split("pasta = sys.argv")[0])
sorte = np.random.default_rng(51)
DURA, EMENDA = 14.0, 1.5
TOTAL = DURA + EMENDA


def ondula(ritmo, fundo, fase=0.0):
    """Volume que respira, com um numero inteiro de voltas."""
    t = tempo(TOTAL)
    return fundo + (1 - fundo) * (0.5 + 0.5 * np.sin(TAU * round(ritmo * DURA) / DURA * t + fase))


def chuva_(grossa=1.0):
    return chiado(TOTAL, 900, 7000) * 0.5 * ondula(0.21, 0.75) + chiado(TOTAL, 200, 900) * 0.25 + gotas(TOTAL, int(260 * grossa), 900, 2600) * 0.35


def espalha(som, vezes, de=0.0):
    """Repete um som em instantes sorteados."""
    y = np.zeros(int(TOTAL * TAXA))
    for _ in range(vezes):
        s = som()
        i = int(sorte.uniform(de, TOTAL - len(s) / TAXA - 0.05) * TAXA)
        y[i:i + len(s)] += s * sorte.uniform(0.4, 1)
    return y


def grilo():
    d = 0.42
    t = tempo(d)
    return np.sin(TAU * 4300 * t) * (np.sin(TAU * 31 * t) > 0.1) * onda(d) * 0.5


def sirene():
    d = 5.0
    t = tempo(d)
    return faixa(np.sin(TAU * np.cumsum(620 + 170 * np.sin(TAU * 0.55 * t)) / TAXA), 200, 1100) * onda(d) * 0.5


def sino(base, pressa=2.0):
    return lambda: metal(2.6, base * sorte.choice([1, 1.122, 1.335, 1.498]), pressa, (1, 2.7, 5.2))


def range_():
    d = sorte.uniform(0.8, 1.6)
    t = tempo(d)
    f = sorte.uniform(280, 420)
    dente = np.sin(TAU * np.cumsum(f * (1 + 0.25 * np.sin(TAU * 1.1 * t + 1))) / TAXA)
    return faixa(np.tanh(4 * dente) * (0.6 + 0.4 * np.sin(TAU * 38 * t)), 250, 2600) * onda(d) * 0.4


def caixinha():
    """Musica de carrossel quase sem corda: notas proprias, meio desafinadas."""
    notas = [0, 4, 7, 12, 11, 7, 4, 2, 5, 9, 14, 12, 9, 5, 4, 0]
    y = np.zeros(int(TOTAL * TAXA))
    for i, n in enumerate(notas * 2):
        s = metal(0.9, 523 * 2 ** ((n + sorte.uniform(-0.25, 0.1)) / 12), 5, (1, 3.0, 6.1))
        k = int((0.2 + i * 0.44) * TAXA)
        s = s[: max(0, len(y) - k)]
        y[k:k + len(s)] += s
    return faixa(y, 400, 3200)


def buzina():
    d = 3.4
    t = tempo(d)
    return faixa(sum(np.tanh(2 * np.sin(TAU * f * t)) for f in (87, 110, 131)), 60, 500) * onda(d, 0.3) * 0.5


def corrente_balanca():
    return metal(0.5, sorte.uniform(500, 900), 9, (1, 1.51, 2.63, 3.9)) * 0.5


def batucada():
    """Ensaio la longe: surdo de duas alturas, caixa e tamborim. Oito compassos cabem certo na volta do som."""
    y = np.zeros(int(TOTAL * TAXA) + TAXA)
    passo = DURA / (7 * 16)

    def bate(s, i):
        k = int(i * passo * TAXA)
        if k < len(y):
            s = s[: len(y) - k]
            y[k:k + len(s)] += s

    t = tempo(0.45)
    surdo = [np.sin(TAU * np.cumsum(f * (1 + 0.5 * np.exp(-t * 40))) / TAXA) * np.exp(-t * 7) for f in (62, 82)]
    for c in range(8):
        for i in range(16):
            n = c * 16 + i
            if i % 8 == 0:
                bate(surdo[(i // 8 + 1) % 2] * 1.0, n)
            if i in (6, 14):
                bate(surdo[1] * 0.35, n)
            bate(faixa(chiado(0.06, 900, 3200) * onda(0.06), 700, 3000) * (0.34 if i % 4 == 3 else 0.14), n)
            if i in (0, 3, 6, 8, 10, 13, 15):
                bate(np.sin(TAU * 760 * tempo(0.05)) * np.exp(-tempo(0.05) * 70) * 0.30, n)
    return faixa(y[:int(TOTAL * TAXA)], 45, 1500)


def estalo_de_gelo():
    """O mar congelado se ajeitando: um tranco grave e o assobio que corre pelo gelo."""
    d = sorte.uniform(0.9, 1.5)
    t = tempo(d)
    f = 1900 * np.exp(-t * 7) + sorte.uniform(180, 260)
    return np.sin(TAU * np.cumsum(f) / TAXA) * np.exp(-t * 5) * 0.4 + faixa(chiado(d, 60, 900) * np.exp(-t * 22), 60, 900) * 0.9


def baleia():
    """Canto comprido, ouvido por baixo do gelo."""
    d = 4.2
    t = tempo(d)
    f = 150 + 70 * np.sin(TAU * 0.24 * t - 0.6) + 26 * np.sin(TAU * 0.9 * t)
    y = np.sin(TAU * np.cumsum(f) / TAXA) + 0.35 * np.sin(TAU * np.cumsum(2.01 * f) / TAXA)
    return faixa(y, 80, 700) * onda(d, 0.4) * 0.5


def caixa_de_som():
    """Festa em outra laje: so o grave atravessa o morro, com um batuque de madeira por cima. Oito compassos na volta."""
    y = np.zeros(int(TOTAL * TAXA) + TAXA)
    passo = DURA / (8 * 16)
    t = tempo(0.30)
    grave = np.sin(TAU * np.cumsum(54 * (1 + 1.1 * np.exp(-t * 34))) / TAXA) * np.exp(-t * 9)
    for c in range(9):
        for i in range(16):
            som = None
            if i in (0, 6, 11):
                som = grave * (1.0 if i == 0 else 0.7)
            elif i in (3, 8, 14):
                som = np.sin(TAU * (230 if c % 4 == 3 else 196) * tempo(0.09)) * np.exp(-tempo(0.09) * 38) * 0.42
            k = int((c * 16 + i) * passo * TAXA)
            if som is not None and k + len(som) < len(y):
                y[k:k + len(som)] += som
    return faixa(y[:int(TOTAL * TAXA)], 42, 620)


def passarinho():
    """Tres assobios que descem, com o do meio mais alto."""
    y = np.zeros(int(0.95 * TAXA))
    for de, dura, f0, f1 in ((0.0, 0.16, 2500, 2900), (0.24, 0.30, 3300, 2500), (0.62, 0.22, 2700, 2150)):
        s = np.sin(TAU * np.cumsum(np.linspace(f0, f1, int(dura * TAXA))) / TAXA) * onda(dura, 0.3)
        i = int(de * TAXA)
        y[i:i + len(s)] += s[: len(y) - i]
    return y * 0.5


def papel():
    """A rabiola batendo no vento."""
    d = sorte.uniform(0.7, 1.3)
    t = tempo(d)
    return faixa(chiado(d, 900, 3600), 900, 3600) * (0.5 + 0.5 * np.sin(TAU * (17 + 6 * np.sin(TAU * 1.3 * t)) * t)) ** 3 * onda(d, 0.4)


def goteira():
    """Pingo que cai no lago: um estalo curto que sobe de tom, e a volta dele no vidro."""
    d = 0.5
    t = tempo(d)
    f = sorte.uniform(620, 980)
    y = np.sin(TAU * np.cumsum(f * (1 + 0.9 * np.minimum(t / 0.05, 1))) / TAXA) * np.exp(-t * 34)
    k = int(0.13 * TAXA)
    y[k:] += y[:-k] * 0.35
    return y * 0.7


def sapo():
    """Tres coaxadas, a boca abrindo em cada uma."""
    y = np.zeros(int(1.15 * TAXA))
    base = sorte.uniform(96, 128)
    for i in range(3):
        d = 0.24
        t = tempo(d)
        s = np.tanh(5 * np.sin(TAU * base * (1 + 0.12 * t / d) * t)) * (0.55 + 0.45 * np.sin(TAU * 41 * t))
        s = (faixa(s, 260, 520) + faixa(s, 900, 1500) * 0.5) * onda(d, 0.5)
        k = int(i * 0.33 * TAXA)
        y[k:k + len(s)] += s
    return y * 0.8


def cigarra():
    """Zumbido que cresce e some, com o tremor das asas."""
    d = sorte.uniform(3.0, 4.2)
    t = tempo(d)
    return faixa(chiado(d, 3600, 6200), 3800, 6000) * (0.5 + 0.5 * np.sin(TAU * 58 * t)) * onda(d, 0.6) ** 1.5


AMBIENTES = {
    "telhados_cidade": lambda: chuva_() + faixa(chiado(TOTAL, 40, 160), 40, 160) * 0.5 + np.sin(TAU * 100 * tempo(TOTAL)) * 0.03 + espalha(sirene, 1, 2) * 0.10,
    "telhados_japao": lambda: chiado(TOTAL, 180, 700) * 0.35 * ondula(0.14, 0.3) + espalha(grilo, 26) * 0.14 + espalha(sino(880), 4) * 0.12,
    "parque": lambda: chiado(TOTAL, 120, 600) * 0.45 * ondula(0.14, 0.3) + espalha(range_, 6) * 0.34 + caixinha() * 0.13,
    "drive_in": lambda: chiado(TOTAL, 150, 900) * 0.4 * ondula(0.21, 0.25) + espalha(grilo, 18) * 0.12 + pedacos(TOTAL, 240, 1500, 5000) * 0.10,
    "porto": lambda: chuva_(1.4) * 0.9 + chiado(TOTAL, 60, 420) * 0.6 * ondula(0.14, 0.15) + espalha(buzina, 1, 3) * 0.16 + espalha(corrente_balanca, 7) * 0.12,
    "barracao": lambda: chiado(TOTAL, 90, 420) * 0.22 * ondula(0.14, 0.4) + batucada() * 0.6 + espalha(corrente_balanca, 3) * 0.07,
    "navio": lambda: chiado(TOTAL, 140, 620) * 0.5 * ondula(0.14, 0.25) + chiado(TOTAL, 700, 1500) * 0.12 * ondula(0.21, 0.1, 1.0) + espalha(estalo_de_gelo, 5) * 0.30 + espalha(baleia, 1, 4) * 0.22,
    "laje": lambda: chiado(TOTAL, 160, 760) * 0.42 * ondula(0.14, 0.4) + caixa_de_som() * 0.55 + espalha(passarinho, 5) * 0.12 + espalha(papel, 6) * 0.14,
    "estufa": lambda: chiado(TOTAL, 110, 480) * 0.26 * ondula(0.14, 0.4) + espalha(goteira, 22) * 0.24 + espalha(sapo, 5) * 0.20 + espalha(cigarra, 3) * 0.10 + espalha(passarinho, 6) * 0.11,
}


def sem_emenda(y):
    n, m = int(DURA * TAXA), int(EMENDA * TAXA)
    k = np.linspace(0, 1, m)
    volta = y[:n].copy()
    volta[:m] = y[:m] * np.sqrt(k) + y[n:n + m] * np.sqrt(1 - k)
    return volta


def salvar_volta(caminho, x):
    x = faixa(sem_emenda(x), 30, 9000)
    x = x[::2] / np.abs(x).max() * 0.7
    with wave.open(caminho, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(TAXA // 2)
        w.writeframes((x * 32767).astype("<i2").tobytes())


pasta = sys.argv[sys.argv.index("--") + 1]
for nome, receita in AMBIENTES.items():
    salvar_volta(os.path.join(pasta, "ambiente", nome + ".wav"), receita())
queda = junta(0.75, (varre_chiado(0.7, 2600, 260) * onda(0.7, 0.35), 0.9), (sobe(0.6, 900, 170)[::1] * onda(0.6, 0.3), 0.22))
salvar(os.path.join(pasta, "queda.wav"), sala(queda, 0.2, 0.5), -11.0)
print("AMBIENTES", len(AMBIENTES))
