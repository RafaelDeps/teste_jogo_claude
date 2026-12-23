"""Cria os sons finais da luta do zero: cada um soma um corpo grave, um estalo e uma textura, com um resto de sala.
Uso: blender -b --factory-startup -P ferramentas/gerar_sons.py -- arte/sons
Som com N versoes sai como nome.wav, nome_2.wav ... ; o jogo sorteia entre elas."""
import os
import sys
import wave

import numpy as np

TAXA = 44100
sorte = np.random.default_rng(23)
TAU = 2 * np.pi


def tempo(dura):
    return np.arange(int(dura * TAXA)) / TAXA


def faixa(x, de, ate):
    f = np.fft.rfftfreq(len(x), 1 / TAXA)
    g = 1 / np.sqrt(1 + (f / ate) ** 6) / np.sqrt(1 + (de / np.maximum(f, 1)) ** 6)
    return np.fft.irfft(np.fft.rfft(x) * g, len(x))


def chiado(dura, de, ate):
    x = faixa(sorte.standard_normal(int(dura * TAXA)), de, ate)
    return x / np.abs(x).max()


def desce(dura, de, ate, pressa=30.0):
    """Tom que cai depressa de uma altura para outra: o corpo de toda pancada."""
    t = tempo(dura)
    return np.sin(TAU * np.cumsum(ate + (de - ate) * np.exp(-t * pressa)) / TAXA)


def sobe(dura, de, ate):
    return np.sin(TAU * np.cumsum(np.geomspace(de, ate, int(dura * TAXA))) / TAXA)


def cai(dura, pressa, ataque=0.001):
    t = tempo(dura)
    return np.minimum(1, t / ataque) * np.exp(-t * pressa)


def onda(dura, topo=0.5):
    """Sobe ate o topo e desce: coisa que passa perto."""
    t = tempo(dura) / dura
    return np.where(t < topo, np.sin(np.pi / 2 * t / topo), np.cos(np.pi / 2 * (t - topo) / (1 - topo))) ** 2


def metal(dura, base, pressa, parciais=(1, 2.76, 5.4, 8.93)):
    t = tempo(dura)
    return sum(np.sin(TAU * base * p * t + i) * np.exp(-t * pressa * (1 + i * 0.7)) / (1 + i) for i, p in enumerate(parciais))


def varre_chiado(dura, de, ate, largura=0.5):
    """Chiado cuja cor anda: vento, agua, jato."""
    n, m = int(dura * TAXA), 1024
    saida, janela = np.zeros(n + m), np.hanning(m)
    for i in range(0, n, m // 4):
        centro = de * (ate / de) ** (i / n)
        saida[i:i + m] += faixa(sorte.standard_normal(m), centro * (1 - largura), centro * (1 + largura)) * janela
    return saida[:n] / np.abs(saida).max()


def gotas(dura, quantas, de, ate):
    y = np.zeros(int(dura * TAXA))
    for _ in range(quantas):
        d = sorte.uniform(0.02, 0.06)
        g = sobe(d, sorte.uniform(de, ate), sorte.uniform(ate, ate * 1.7)) * cai(d, 60)
        i = int(sorte.uniform(0, dura - d) * TAXA)
        y[i:i + len(g)] += g * sorte.uniform(0.4, 1)
    return y


def pedacos(dura, quantos, de, ate, pressa=60):
    """Muitos estalinhos: pedra rolando, brasa, metal solto."""
    y = np.zeros(int(dura * TAXA))
    for _ in range(quantos):
        d = 0.03
        p = chiado(d, de, ate) * cai(d, pressa * 2)
        i = int(sorte.beta(1.2, 3) * (dura - d) * TAXA)
        y[i:i + len(p)] += p * sorte.uniform(0.2, 1)
    return y


def junta(dura, *partes):
    y = np.zeros(int(dura * TAXA))
    for p in partes:
        som, volume, onde = (*p, 0.0)[:3]
        i = int(onde * TAXA)
        som = som[: len(y) - i]
        y[i:i + len(som)] += som * volume
    return y


def sala(y, quanto=0.12, dura=0.35):
    """Resto de som batendo no coliseu."""
    cauda = faixa(sorte.standard_normal(int(dura * TAXA)), 250, 4500) * np.exp(-tempo(dura) * 6.5 / dura)
    n = len(y) + len(cauda)
    eco = np.fft.irfft(np.fft.rfft(y, n) * np.fft.rfft(cauda, n), n)
    return np.concatenate([y, np.zeros(len(cauda))]) + eco / np.abs(eco).max() * np.abs(y).max() * quanto


def leve(v):
    k = 1 + (v - 1.5) * 0.09
    return sala(junta(0.17, (desce(0.17, 210 * k, 85 * k) * cai(0.17, 26), 0.9), (chiado(0.06, 1300 * k, 9000) * cai(0.06, 70), 1.3),
                      (chiado(0.12, 250, 1100 * k) * cai(0.12, 38), 0.5)), 0.08, 0.2)


def pesado(v):
    k = 1 + (v - 1) * 0.1
    return sala(junta(0.5, (desce(0.5, 170 * k, 42 * k, 24) * cai(0.5, 8), 1.0), (chiado(0.09, 1300, 9000) * cai(0.09, 48), 1.4),
                      (np.tanh(3 * chiado(0.35, 120, 900 * k) * cai(0.35, 15)), 0.5), (pedacos(0.35, 9, 700, 3200), 0.25, 0.03)), 0.16, 0.5)


def golpe_no_ar(v):
    k = 1 + (v - 1) * 0.16
    return varre_chiado(0.17, 700 * k, 2300 * k) * onda(0.17, 0.6)


def bloqueio(v):
    k = 1 + (v - 1) * 0.08
    return sala(junta(0.22, (metal(0.22, 330 * k, 22), 0.45), (desce(0.2, 240, 120) * cai(0.2, 24), 0.7), (chiado(0.05, 1800, 9000) * cai(0.05, 60), 1.1)), 0.1, 0.2)


def parry(_):
    brilho = metal(0.9, 1175, 5, (1, 1.5, 2, 3.01, 4.2))
    return sala(junta(0.95, (sobe(0.05, 900, 3800) * onda(0.05, 0.9), 0.5), (brilho, 0.6, 0.045), (metal(0.6, 587, 7), 0.4, 0.045),
                      (chiado(0.08, 3000, 12000) * cai(0.08, 45), 0.7, 0.045), (desce(0.3, 160, 55) * cai(0.3, 12), 0.6, 0.045)), 0.2, 0.7)


def muro(_):
    return sala(junta(0.8, (desce(0.8, 120, 31, 18) * cai(0.8, 5.5), 1.0), (np.tanh(3 * chiado(0.5, 90, 700) * cai(0.5, 9)), 0.6),
                      (chiado(0.08, 1000, 8000) * cai(0.08, 45), 1.2), (pedacos(0.75, 38, 400, 2600), 0.5, 0.04)), 0.22, 0.7)


def dash(v):
    k = 1 + (v - 0.5) * 0.14
    return junta(0.26, (varre_chiado(0.26, 2600 * k, 420 * k) * onda(0.26, 0.25), 1.0), (desce(0.12, 190, 70) * cai(0.12, 26), 0.35))


def pulo(v):
    k = 1 + (v - 0.5) * 0.12
    return junta(0.18, (sobe(0.14, 210 * k, 560 * k) * cai(0.14, 16, 0.006), 0.6), (varre_chiado(0.18, 500, 1700) * onda(0.18, 0.3), 0.5))


def gongo(_):
    t = tempo(2.0)
    treme = 1 + 0.12 * np.sin(TAU * 5 * t)
    return sala(junta(2.0, (metal(2.0, 98, 1.7, (1, 1.48, 2.02, 2.74, 3.71, 5.1, 6.8)) * treme, 0.7),
                      (chiado(0.9, 1800, 7000) * onda(0.9, 0.15) * 0.4, 0.4), (desce(0.4, 130, 49) * cai(0.4, 9), 0.7)), 0.25, 1.0)


def fogo(_):
    ronco = chiado(0.65, 70, 480) * (0.75 + 0.25 * chiado(0.65, 8, 34))
    return sala(junta(0.7, (np.tanh(2.5 * ronco * cai(0.65, 5, 0.02)), 0.9), (varre_chiado(0.45, 2600, 700) * cai(0.45, 7, 0.01), 0.7),
                      (desce(0.3, 230, 55) * cai(0.3, 11), 0.6), (pedacos(0.6, 26, 2500, 9000), 0.35, 0.05)), 0.12, 0.4)


def agua(_):
    return sala(junta(0.6, (varre_chiado(0.5, 500, 2700, 0.7) * onda(0.5, 0.35), 0.9), (gotas(0.55, 22, 380, 900), 0.4), (desce(0.25, 300, 90, 14) * cai(0.25, 13, 0.01), 0.45)), 0.15, 0.4)


def terra(_):
    ronco = np.tanh(3 * chiado(0.8, 45, 260) * onda(0.8, 0.2))
    return sala(junta(0.95, (ronco, 0.8), (desce(0.6, 100, 30, 15) * cai(0.6, 6), 0.9), (pedacos(0.9, 60, 300, 2300), 0.6)), 0.2, 0.6)


def especial(_):
    t = tempo(1.15)
    sobe_junto = sum(np.sin(TAU * np.cumsum(np.geomspace(f, f * 4, len(t))) / TAXA) for f in (110, 165, 220.7)) * (t / 1.15) ** 1.5
    return sala(junta(1.5, (np.tanh(sobe_junto), 0.55), (varre_chiado(1.15, 300, 6500) * (t / 1.15) ** 2, 0.6),
                      (metal(0.5, 880, 7), 0.5, 1.1), (desce(0.4, 150, 40) * cai(0.4, 9), 1.0, 1.1), (chiado(0.1, 2000, 9000) * cai(0.1, 35), 0.6, 1.1)), 0.2, 0.7)


def negado(_):
    t = tempo(0.09)
    toque = faixa(np.sign(np.sin(TAU * 155 * t)), 100, 1500) * cai(0.09, 30, 0.003)
    return junta(0.2, (toque, 0.6), (toque, 0.45, 0.085))


def spray(v):
    k = 1 + (v - 1) * 0.12
    return junta(0.2, (chiado(0.16, 2600 * k, 9500) * cai(0.16, 17, 0.004), 0.7), (sobe(0.05, 900 * k, 420 * k) * cai(0.05, 45), 0.55), (gotas(0.16, 4, 500, 1100), 0.35, 0.03))


def estouro(_):
    return sala(junta(0.8, (desce(0.6, 190, 38, 20) * cai(0.6, 7), 1.0), (np.tanh(3 * chiado(0.4, 150, 1500) * cai(0.4, 12)), 0.6),
                      (chiado(0.08, 1500, 9000) * cai(0.08, 45), 1.1), (gotas(0.7, 26, 300, 900), 0.45, 0.06)), 0.18, 0.6)


def mergulho(_):
    return sala(junta(0.6, (desce(0.35, 620, 110, 11) * cai(0.35, 8, 0.004), 0.6), (gotas(0.55, 18, 220, 620), 0.6, 0.03), (varre_chiado(0.4, 1900, 350) * onda(0.4, 0.2), 0.5)), 0.15, 0.4)


def tiro(_):
    engate = junta(0.12, (metal(0.06, 1500, 60), 0.4), (metal(0.06, 1050, 55), 0.5, 0.055), (chiado(0.03, 2000, 8000) * cai(0.03, 90), 0.4, 0.055))
    return sala(junta(0.95, (np.tanh(5 * chiado(0.4, 90, 5200) * cai(0.4, 17)), 0.85), (desce(0.45, 210, 40, 26) * cai(0.45, 10), 1.0), (engate, 0.45, 0.5)), 0.22, 0.6)


def jato(_):
    chama = np.tanh(3 * chiado(0.6, 100, 1300) * onda(0.6, 0.25))
    return sala(junta(0.65, (chama, 0.7), (varre_chiado(0.6, 500, 3600) * onda(0.6, 0.45), 0.6), (sobe(0.5, 75, 260) * onda(0.5, 0.5), 0.45)), 0.12, 0.35)


def engate(_):
    def clique(f):
        return junta(0.12, (metal(0.12, f, 42), 0.6), (chiado(0.03, 1800, 9000) * cai(0.03, 95), 0.8), (desce(0.08, 260, 130) * cai(0.08, 40), 0.5))
    return sala(junta(0.28, (clique(820), 0.8), (clique(1240), 1.0, 0.09)), 0.1, 0.2)


def tirinho(v):
    k = 1 + (v - 1) * 0.1
    return junta(0.14, (np.tanh(3 * chiado(0.1, 500 * k, 6500) * cai(0.1, 48)), 0.7), (desce(0.12, 480 * k, 150) * cai(0.12, 34), 0.7))


def carregou(_):
    notas = [(metal(0.4, f, 9, (1, 2, 3)), 0.5, i * 0.06) for i, f in enumerate((523, 659, 784, 1046))]
    return sala(junta(0.6, *notas, (varre_chiado(0.3, 900, 5000) * onda(0.3, 0.7), 0.25)), 0.15, 0.4)


def corrente(_):
    """Elos correndo pela mao, o puxao e um rastro grave de sombra."""
    elos = [(metal(0.07, sorte.uniform(1500, 2900), 55), sorte.uniform(0.35, 0.8), i * 0.017 + sorte.uniform(0, 0.006)) for i in range(13)]
    return sala(junta(0.5, *elos, (varre_chiado(0.3, 700, 3000) * onda(0.3, 0.35), 0.5), (metal(0.25, 610, 16), 0.7, 0.2),
                      (desce(0.35, 150, 52) * cai(0.35, 9), 0.6, 0.18)), 0.14, 0.4)


def carta(v):
    """Papel duro estalando no dedo e cortando o ar."""
    k = 1 + (v - 1) * 0.14
    return junta(0.24, (chiado(0.02, 1800 * k, 8000) * cai(0.02, 190), 1.0), (metal(0.05, 760 * k, 90), 0.35),
                 (varre_chiado(0.2, 1300 * k, 3800 * k) * onda(0.2, 0.3), 0.6, 0.01))


def sombra(_):
    """Estouro abafado que puxa o ar para dentro antes de bater."""
    return sala(junta(0.55, (varre_chiado(0.09, 300, 1800) * onda(0.09, 0.9), 0.45), (desce(0.45, 210, 44, 16) * cai(0.45, 9), 1.0, 0.07),
                      (np.tanh(2.5 * chiado(0.3, 120, 900) * cai(0.3, 14)), 0.6, 0.07), (sobe(0.3, 190, 120) * onda(0.3, 0.2), 0.25, 0.1)), 0.2, 0.5)


def corte(_):
    """Lamina larga: um assobio que desce e um fio de metal."""
    return sala(junta(0.5, (varre_chiado(0.38, 4200, 600, 0.6) * onda(0.38, 0.2), 1.0), (metal(0.3, 1250, 15), 0.28, 0.01),
                      (desce(0.35, 260, 62, 14) * cai(0.35, 9, 0.01), 0.7)), 0.16, 0.45)


def rola(_):
    """Osso quicando na pedra, cada vez mais perto do chao."""
    tempos = [0.0, 0.4, 0.62, 0.73, 0.79, 0.83]
    toque = lambda k: junta(0.07, (metal(0.06, 1500 * k, 85, (1, 1.7, 2.9)), 0.8), (chiado(0.03, 900, 5000) * cai(0.03, 150), 0.7))
    return sala(junta(0.95, *[(toque(sorte.uniform(0.85, 1.2)), 1.0 / (1 + i * 0.35), t) for i, t in enumerate(tempos)]), 0.12, 0.3)


def parou(_):
    """O numero aparece: um toque seco e uma nota grave."""
    return sala(junta(0.4, (metal(0.3, 392, 12, (1, 2, 3.01)), 0.7), (desce(0.12, 420, 130) * cai(0.12, 30), 0.9)), 0.16, 0.4)


def azar(_):
    """Tres notas tortas caindo."""
    notas = [(desce(0.2, f, f * 0.8, 9) * cai(0.2, 9, 0.004), 0.8, i * 0.12) for i, f in enumerate((330, 277, 208))]
    return sala(junta(0.7, *notas, (np.tanh(2 * chiado(0.25, 90, 600) * cai(0.25, 14)), 0.7)), 0.15, 0.4)


def pressa(_):
    return sala(junta(0.5, (sobe(0.32, 180, 760) * onda(0.32, 0.7), 0.6), (varre_chiado(0.4, 600, 4200) * onda(0.4, 0.55), 0.8)), 0.12, 0.35)


def cura(_):
    notas = [(metal(0.6, f, 5.5, (1, 2, 3)), 0.5, i * 0.08) for i, f in enumerate((294, 440, 587))]
    return sala(junta(0.9, *notas, (varre_chiado(0.5, 1500, 3500) * onda(0.5, 0.5), 0.15)), 0.25, 0.6)


def buraco(_):
    """Ronco que respira e puxa o ar enquanto o buraco esta aberto."""
    t = tempo(2.2)
    ronco = np.sin(TAU * 46 * t + 2.2 * np.sin(TAU * 3.1 * t)) * onda(2.2, 0.25)
    vento = varre_chiado(2.2, 240, 900, 0.7) * onda(2.2, 0.3) * (0.7 + 0.3 * np.sin(TAU * 3.1 * t))
    return sala(junta(2.3, (ronco, 0.9), (vento, 0.7), (desce(0.4, 300, 48, 9) * cai(0.4, 7, 0.01), 0.7)), 0.14, 0.5)


def roubo(_):
    """Tudo ao contrario: o ar corre para dentro e fecha num estalo."""
    puxa = (varre_chiado(0.42, 300, 5200) * np.linspace(0, 1, len(tempo(0.42))) ** 2.2)
    fundo = sobe(0.42, 55, 260) * np.linspace(0, 1, len(tempo(0.42))) ** 1.5
    return sala(junta(0.95, (puxa, 0.8), (fundo, 0.8), (desce(0.35, 260, 42, 10) * cai(0.35, 10), 1.0, 0.41), (metal(0.3, 700, 14, (1, 1.51, 2.4)), 0.5, 0.41)), 0.2, 0.5)


# som: (receita, versoes, forca em dB dos 50 ms mais altos, para o volume de cada um na luta continuar o mesmo)
SONS = {
    "impacto_leve": (leve, 4, -9.0),
    "impacto_pesado": (pesado, 3, -5.5),
    "vento": (golpe_no_ar, 3, -17.0),
    "defesa": (bloqueio, 3, -12.0),
    "defesa_perfeita": (parry, 1, -8.5),
    "muro": (muro, 1, -5.0),
    "dash": (dash, 2, -13.0),
    "pulo": (pulo, 2, -13.5),
    "gongo": (gongo, 1, -7.5),
    "fogo": (fogo, 1, -7.5),
    "agua": (agua, 1, -11.0),
    "terra": (terra, 1, -5.5),
    "especial": (especial, 1, -8.0),
    "negado": (negado, 1, -15.0),
    "spray": (spray, 3, -13.0),
    "estouro": (estouro, 1, -6.0),
    "mergulho": (mergulho, 1, -10.5),
    "tiro": (tiro, 1, -6.0),
    "jato": (jato, 1, -9.5),
    "engate": (engate, 1, -13.5),
    "tirinho": (tirinho, 3, -13.0),
    "carregou": (carregou, 1, -11.0),
    "corrente": (corrente, 1, -11.0),
    "carta": (carta, 3, -15.0),
    "sombra": (sombra, 1, -8.0),
    "corte": (corte, 1, -8.5),
    "rola": (rola, 1, -13.0),
    "parou": (parou, 1, -11.0),
    "azar": (azar, 1, -9.5),
    "pressa": (pressa, 1, -11.0),
    "cura": (cura, 1, -12.0),
    "buraco": (buraco, 1, -10.0),
    "roubo": (roubo, 1, -8.0),
}


def alto(y):
    """Energia em dB dos 50 ms mais fortes."""
    janela = int(0.05 * TAXA)
    soma = np.concatenate([[0], np.cumsum(y * y)])
    return 10 * np.log10((soma[janela:] - soma[:-janela]).max() / janela)


def salvar(caminho, x, forca):
    x = x - faixa(x, 0.1, 18)
    x = x / np.abs(x).max()
    # Acha quanto empurrar para chegar na forca pedida: so o que passa do limite e amassado, uma vez.
    menos, mais = 0.01, 20.0
    for _ in range(24):
        ganho = (menos * mais) ** 0.5
        y = np.tanh(x * ganho / 0.93) * 0.93
        menos, mais = (ganho, mais) if alto(y) < forca else (menos, ganho)
    x = y
    pontas = np.minimum(1, np.minimum(np.arange(len(x)) / 30, np.arange(len(x))[::-1] / 600))
    dados = (x * pontas * 32767).astype("<i2")
    with wave.open(caminho, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(TAXA)
        w.writeframes(dados.tobytes())


pasta = sys.argv[sys.argv.index("--") + 1]
for nome, (receita, versoes, forca) in SONS.items():
    for v in range(versoes):
        salvar(os.path.join(pasta, nome + (f"_{v + 1}" if v else "") + ".wav"), receita(v), forca)
print("SONS", sum(s[1] for s in SONS.values()), "arquivos")
