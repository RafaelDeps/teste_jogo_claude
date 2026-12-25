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


def garganta(dura, notas, formantes, aspero=0.4, ronco=28.0):
    """Voz de bicho: serra grave que muda de nota, tremida, passando por ressonancias da boca."""
    t = tempo(dura)
    f = np.interp(t / dura, np.linspace(0, 1, len(notas)), notas) * (1 + 0.02 * faixa(sorte.standard_normal(len(t)), 1, 14) * 6)
    fase = np.cumsum(f) / TAXA
    serra = 2 * (fase % 1) - 1 + 0.5 * sorte.standard_normal(len(t))
    serra = serra * (1 - aspero + aspero * (0.5 + 0.5 * np.sin(TAU * ronco * t + 1.5 * np.sin(TAU * 5 * t))))
    y = sum(faixa(serra, c * 0.82, c * 1.2) * v for c, v in formantes)
    return y / np.abs(y).max()


def lanca(_):
    """Haste comprida cortando o ar."""
    return sala(junta(0.42, (varre_chiado(0.34, 2600, 700, 0.45) * onda(0.34, 0.18), 1.0), (metal(0.12, 520, 34, (1, 1.8, 3.1)), 0.4),
                      (desce(0.2, 240, 90) * cai(0.2, 18), 0.6)), 0.1, 0.3)


def sino(_):
    """Coleira de sinos girando: tres toques tortos."""
    toques = [(metal(0.5, f, 9, (1, 2.4, 3.9, 5.3)), v, i) for f, v, i in ((1320, 0.6, 0.0), (1560, 0.5, 0.09), (1240, 0.7, 0.2))]
    return sala(junta(0.8, *toques, (varre_chiado(0.25, 900, 2600) * onda(0.25, 0.4), 0.3)), 0.22, 0.5)


def lobo(_):
    """Estalo eletrico e um rosnado que vira uivo curto."""
    voz = garganta(0.75, (150, 210, 330, 420, 390), ((520, 1.0), (1150, 0.8), (2300, 0.3)), 0.35, 34) * onda(0.75, 0.35)
    return sala(junta(1.0, (chiado(0.05, 1500, 9000) * cai(0.05, 70), 1.0), (pedacos(0.4, 26, 2000, 9000), 0.7), (voz, 0.9, 0.05)), 0.22, 0.6)


def urso(_):
    """Gelo rachando e um urro grave."""
    voz = garganta(1.0, (62, 88, 96, 80, 58), ((310, 1.0), (720, 0.7), (1500, 0.25)), 0.55, 24) * onda(1.0, 0.3)
    return sala(junta(1.25, (metal(0.2, 1900, 26, (1, 1.37, 1.9, 2.6)), 0.5), (pedacos(0.45, 30, 1200, 6000), 0.8), (voz, 1.0, 0.06), (desce(0.4, 120, 40) * cai(0.4, 8), 0.6)), 0.2, 0.6)


def mordida(_):
    """Rosnado curto e os dentes fechando com um choque."""
    voz = garganta(0.24, (240, 300, 190), ((700, 1.0), (1500, 0.7)), 0.5, 48) * onda(0.24, 0.4)
    return sala(junta(0.45, (voz, 0.8), (chiado(0.03, 1500, 9000) * cai(0.03, 120), 1.1, 0.17), (pedacos(0.2, 16, 2500, 9000), 0.6, 0.18), (desce(0.14, 260, 80) * cai(0.14, 28), 0.7, 0.17)), 0.12, 0.3)


def patada(_):
    """Peso caindo no chao e gelo saltando."""
    return sala(junta(0.7, (desce(0.4, 170, 36, 18) * cai(0.4, 9), 1.2), (np.tanh(3 * chiado(0.2, 90, 1100) * cai(0.2, 20)), 0.8), (metal(0.25, 2200, 20, (1, 1.41, 2.1)), 0.35, 0.02),
                      (pedacos(0.45, 34, 1500, 7000), 0.7, 0.03)), 0.18, 0.45)


def assobio(_):
    """Dois dedos na boca: sobe, segura e corta."""
    t = tempo(0.5)
    f = np.interp(t, (0, 0.12, 0.3, 0.38, 0.5), (1500, 2350, 2300, 2900, 2050))
    voz = np.sin(TAU * np.cumsum(f) / TAXA) * np.minimum(1, t / 0.02) * np.where(t > 0.42, np.maximum(0, 1 - (t - 0.42) / 0.08), 1)
    return sala(junta(0.55, (voz, 0.8), (chiado(0.5, 1800, 4500) * onda(0.5, 0.4), 0.25)), 0.35, 0.8)


def fera(_):
    """A fera do especial passando: galope, urro e trovao."""
    voz = garganta(0.7, (90, 150, 130, 85), ((380, 1.0), (900, 0.8), (1900, 0.35)), 0.5, 30) * onda(0.7, 0.35)
    patas = [(desce(0.14, 150, 45) * cai(0.14, 24), 0.9, i) for i in (0.0, 0.07, 0.24, 0.31, 0.48, 0.55)]
    return sala(junta(0.95, *patas, (voz, 1.0), (chiado(0.06, 1200, 9000) * cai(0.06, 60), 0.8, 0.22), (varre_chiado(0.8, 300, 1400) * onda(0.8, 0.4), 0.6)), 0.22, 0.6)


def bumbo(dura=0.5, fundo=44, pressa=7):
    """Bumbo de baile: ataque estalado e um grave comprido, um pouco estourado."""
    return np.tanh(2.2 * desce(dura, 190, fundo, 26) * cai(dura, pressa)) + 0.35 * junta(dura, (chiado(0.02, 1500, 7000) * cai(0.02, 160), 1.0))


def grave(_):
    """Subgrave que cresce rente ao chao e faz tudo em volta tremer."""
    treme = faixa(np.sign(np.sin(TAU * 31 * tempo(0.7))) * sorte.standard_normal(len(tempo(0.7))), 200, 1400) * onda(0.7, 0.2)
    return sala(junta(0.95, (bumbo(0.9, 36, 4), 1.2), (treme / np.abs(treme).max(), 0.35, 0.05)), 0.12, 0.4)


def scratch(_):
    """Disco riscado com a mao: vai, volta e corta."""
    t = tempo(0.42)
    mao = np.interp(t, (0, 0.07, 0.13, 0.19, 0.24, 0.34, 0.42), (0, 1, -0.8, 0.9, -1, 0.7, 0))
    fase = np.cumsum(mao * 760) / TAXA
    voz = 2 * (fase % 1) - 1 + 0.6 * np.sin(TAU * fase * 2.02)
    return sala(junta(0.5, (faixa(voz, 350, 3800) * np.abs(mao) ** 0.6, 1.0), (chiado(0.42, 900, 7000) * np.abs(mao), 0.5)), 0.08, 0.25)


def caixa(_):
    """Caixa pesada batendo no chao e o estalo do cabo ligando."""
    zumbe = np.sign(np.sin(TAU * 60 * tempo(0.28))) * cai(0.28, 9, 0.02)
    return sala(junta(0.75, (desce(0.25, 210, 55) * cai(0.25, 16), 1.1), (pedacos(0.15, 12, 500, 2600), 0.8), (chiado(0.02, 1500, 9000) * cai(0.02, 140), 0.9, 0.22), (faixa(zumbe, 80, 1600), 0.35, 0.24)), 0.12, 0.35)


def batida(_):
    """Bumbo curto e uma palma."""
    palma = sum(np.roll(chiado(0.16, 900, 5200) * cai(0.16, 34), int(i * 0.011 * TAXA)) for i in range(3))
    return sala(junta(0.4, (bumbo(0.34, 50, 10), 1.0), (palma / np.abs(palma).max(), 0.5, 0.01)), 0.1, 0.25)


def mudo(_):
    """O disco perde forca ate parar, e sobra o silencio puxando ar."""
    t = tempo(0.8)
    fase = np.cumsum(330 * np.maximum(0, 1 - t / 0.42) ** 1.4) / TAXA
    para = faixa(2 * (fase % 1) - 1 + np.sin(TAU * fase * 1.5), 60, 2400) * np.where(t < 0.42, 1, 0) * np.maximum(0, 1 - t / 0.46) ** 0.4
    ar = varre_chiado(0.8, 500, 6500) * np.linspace(0, 1, len(t)) ** 3
    return junta(0.82, (para, 1.0), (ar, 0.45))


def drop(_):
    """O grave volta de uma vez, com a corneta do paredao por cima."""
    t = tempo(0.45)
    corneta = np.tanh(3 * sum(np.sin(TAU * f * t * (1 + 0.004 * np.sin(TAU * 6 * t))) for f in (233, 294, 349))) * cai(0.45, 5, 0.01)
    return sala(junta(1.1, (bumbo(1.0, 34, 3.6), 1.3), (chiado(0.25, 200, 6000) * cai(0.25, 15), 0.9), (corneta, 0.4, 0.02)), 0.18, 0.5)


def aco(dura, base, pressa):
    """Fio de lamina cantando: parciais tortos e muito agudos."""
    return metal(dura, base, pressa, (1, 1.34, 2.09, 2.83, 3.77))


def saque(_):
    """A espada raspa a boca da bainha e ja passou."""
    raspa = varre_chiado(0.09, 2500, 9000, 0.35) * onda(0.09, 0.85)
    return sala(junta(0.75, (raspa, 0.8), (varre_chiado(0.24, 7500, 900, 0.5) * onda(0.24, 0.12), 1.1, 0.07), (aco(0.6, 2350, 7), 0.34, 0.07),
                      (desce(0.2, 300, 70) * cai(0.2, 18), 0.6, 0.07)), 0.2, 0.5)


def aparo(_):
    """Aco contra aco, e a resposta no mesmo folego."""
    return sala(junta(0.8, (chiado(0.05, 2500, 12000) * cai(0.05, 70), 1.0), (aco(0.7, 1720, 6), 0.5), (varre_chiado(0.2, 6500, 800, 0.5) * onda(0.2, 0.2), 1.0, 0.09),
                      (desce(0.25, 240, 55) * cai(0.25, 14), 0.8, 0.1)), 0.2, 0.55)


def meialua(_):
    """Luz girando no ar: um assobio que vai e um que volta."""
    t = tempo(0.7)
    pulsa = 0.6 + 0.4 * np.sin(TAU * 13 * t)
    return sala(junta(0.75, (varre_chiado(0.7, 900, 3600, 0.4) * onda(0.7, 0.25) * pulsa, 0.9), (sobe(0.7, 420, 880) * onda(0.7, 0.2) * pulsa, 0.35),
                      (aco(0.5, 1980, 9), 0.2)), 0.18, 0.5)


def milcortes(_):
    """Uma passada, silencio, e os cortes chegando atrasados um atras do outro."""
    partes = [(varre_chiado(0.3, 8000, 700, 0.5) * onda(0.3, 0.1), 1.2), (aco(0.9, 2100, 4.5), 0.35)]
    for i in range(13):
        k = sorte.uniform(0.8, 1.3)
        partes.append((varre_chiado(0.09, 8000 * k, 2600 * k, 0.4) * onda(0.09, 0.3), 0.55 + 0.04 * i, 0.16 + 0.04 * i + sorte.uniform(0, 0.015)))
        partes.append((aco(0.2, 2300 * k, 20), 0.12, 0.17 + 0.04 * i))
    return sala(junta(1.1, *partes), 0.2, 0.5)


def bainha(_):
    """A guarda encosta na boca da bainha: um toque seco de madeira e metal."""
    return sala(junta(0.3, (varre_chiado(0.1, 6000, 2500, 0.35) * onda(0.1, 0.8), 0.35), (desce(0.1, 900, 420) * cai(0.1, 55), 1.0, 0.1),
                      (chiado(0.02, 1500, 8000) * cai(0.02, 160), 0.9, 0.1), (aco(0.18, 1500, 24), 0.25, 0.1)), 0.16, 0.4)


def agarra(_):
    """Duas maos no corpo de alguem: tapa seco e o ar que sai do peito."""
    return sala(junta(0.45, (chiado(0.05, 900, 7000) * cai(0.05, 65), 1.2), (chiado(0.05, 700, 5000) * cai(0.05, 65), 0.9, 0.035), (desce(0.3, 190, 60) * cai(0.3, 15), 1.0),
                      (varre_chiado(0.28, 1500, 500, 0.6) * onda(0.28, 0.2), 0.55, 0.06)), 0.14, 0.35)


def couro(_):
    """O golpe bate e ela nao para: couro grosso e a placa do cinturao."""
    return sala(junta(0.7, (desce(0.3, 210, 75) * cai(0.3, 16), 0.9), (chiado(0.07, 400, 3500) * cai(0.07, 45), 0.9), (metal(0.7, 640, 6.5, (1, 1.52, 2.41, 3.9)), 0.55)), 0.18, 0.45)


def corrida(_):
    """Passos pesados cada vez mais juntos."""
    partes, t = [(varre_chiado(0.75, 350, 1500, 0.6) * onda(0.75, 0.85), 0.45)], 0.02
    for i in range(6):
        partes.append((desce(0.2, 150 + 8 * i, 48) * cai(0.2, 22), 0.75 + 0.06 * i, t))
        partes.append((chiado(0.05, 500, 3500) * cai(0.05, 70), 0.5, t))
        t += 0.15 - 0.012 * i
    return sala(junta(0.85, *partes), 0.14, 0.35)


def pisao(_):
    """Dois pes, um chao."""
    return sala(junta(1.0, (desce(0.9, 125, 30, 16) * cai(0.9, 5), 1.0), (np.tanh(3 * chiado(0.5, 70, 600) * cai(0.5, 9)), 0.7), (chiado(0.07, 900, 8000) * cai(0.07, 50), 1.1),
                      (pedacos(0.9, 46, 350, 2600), 0.55, 0.05)), 0.2, 0.6)


def cravada(_):
    """O pisao com uma casa em cima, e a lona ecoando."""
    return sala(junta(1.5, (desce(1.4, 160, 26, 11) * cai(1.4, 3.4), 1.0), (np.tanh(4 * chiado(0.8, 60, 700) * cai(0.8, 6)), 0.8), (chiado(0.09, 700, 9000) * cai(0.09, 40), 1.3),
                      (desce(0.5, 95, 62, 9) * cai(0.5, 7), 0.5, 0.16), (pedacos(1.3, 70, 300, 3000), 0.55, 0.06)), 0.26, 0.9)


def plateia(_):
    """Muita gente ao mesmo tempo: vogais altas somadas ao chiado, com palmas."""
    d = 1.5
    t = tempo(d)
    y = np.zeros(len(t))
    for _ in range(46):
        f = sorte.uniform(170, 420) * (1 + 0.10 * np.sin(np.pi * np.clip(t / d + sorte.uniform(-0.1, 0.1), 0, 1)))
        fase = TAU * np.cumsum(f * (1 + 0.012 * np.sin(TAU * sorte.uniform(4, 7) * t + sorte.uniform(0, 6)))) / TAXA
        y += sum(np.sin(fase * k) / k ** 0.7 for k in range(1, 9)) * sorte.uniform(0.4, 1)
    voz = faixa(y, 480, 1500)
    return sala(junta(d, (voz / np.abs(voz).max() * onda(d, 0.3), 0.8), (chiado(d, 600, 3800) * onda(d, 0.3), 0.6), (pedacos(d, 90, 900, 4200, 45), 0.25)), 0.25, 0.8)


def sineta(_):
    """Sineta de ringue: tres toques."""
    toque = metal(0.9, 1180, 5.5, (1, 1.01, 2.72, 4.15, 5.9))
    estalo = chiado(0.02, 2500, 11000) * cai(0.02, 150)
    return sala(junta(1.2, *[(som, forca * 1.0, 0.15 * i) for i in range(3) for som, forca in ((toque, 0.5), (estalo, 0.6))]), 0.2, 0.7)


def neon(_):
    """Roda raspando ate pegar: faisca, um zumbido de letreiro ligando e o risco indo embora."""
    t = tempo(0.8)
    zumbe = np.tanh(3 * (np.sin(TAU * 118 * t) + 0.6 * np.sin(TAU * 236.7 * t) + 0.3 * np.sin(TAU * 473 * t))) * (0.6 + 0.4 * np.sign(np.sin(TAU * 23 * t)) * np.exp(-t * 9))
    return sala(junta(0.8, (chiado(0.12, 2500, 12000) * cai(0.12, 22), 0.8), (zumbe * onda(0.8, 0.15), 0.35, 0.03), (varre_chiado(0.6, 900, 5200, 0.4) * onda(0.6, 0.3), 0.7, 0.05), (pedacos(0.5, 22, 3000, 11000, 90), 0.4)), 0.14, 0.35)


def fita(_):
    """Fita adesiva puxada do rolo e a caixa batendo no peito."""
    d = 0.2
    rasga = chiado(d, 1800, 9000) * (0.5 + 0.5 * np.sign(np.sin(TAU * np.cumsum(np.linspace(70, 210, int(d * TAXA))) / TAXA))) * onda(d, 0.7)
    return sala(junta(0.4, (desce(0.2, 230, 90) * cai(0.2, 24), 1.0), (chiado(0.06, 500, 3500) * cai(0.06, 55), 0.8), (rasga, 0.7, 0.03)), 0.12, 0.3)


def bipes(_):
    """Bipes cada vez mais juntos: a caixa vai abrir."""
    partes, onde, falta = [], 0.0, 0.2
    for i in range(11):
        t = tempo(0.045)
        partes.append((np.sign(np.sin(TAU * (1480 + 34 * i) * t)) * cai(0.045, 30, 0.002), 0.35 + 0.03 * i, onde))
        partes.append((np.sin(TAU * (740 + 17 * i) * t) * cai(0.045, 30, 0.002), 0.5, onde))
        onde += falta
        falta *= 0.86
    return sala(faixa(junta(1.2, *partes), 300, 7000), 0.1, 0.25)


def pino(_):
    """O alfinete espeta no mapa e responde com duas notas."""
    return sala(junta(0.6, (chiado(0.03, 1500, 9000) * cai(0.03, 110), 0.9), (desce(0.12, 420, 170) * cai(0.12, 34), 0.8), (metal(0.4, 988, 10, (1, 2, 3.01)), 0.45, 0.05), (metal(0.45, 1480, 9, (1, 2, 3.01)), 0.5, 0.14)), 0.18, 0.5)


def volta(_):
    """Tudo corre para tras e ela ja freou: ar ao contrario, estalo e roda cantando."""
    puxa = (varre_chiado(0.26, 700, 6500, 0.4) * np.linspace(0, 1, int(0.26 * TAXA)) ** 2)
    t = tempo(0.26)
    canta = np.sin(TAU * np.cumsum(1900 + 500 * np.exp(-t * 9) + 60 * np.sin(TAU * 31 * t)) / TAXA) * cai(0.26, 11, 0.01)
    return sala(junta(0.7, (puxa, 1.0), (sobe(0.26, 180, 900) * np.linspace(0, 1, int(0.26 * TAXA)) ** 3, 0.5), (chiado(0.05, 900, 9000) * cai(0.05, 60), 1.1, 0.25), (desce(0.25, 190, 60) * cai(0.25, 15), 0.9, 0.25), (canta, 0.22, 0.27)), 0.16, 0.4)


def zunido(_):
    """Ela passou."""
    return sala(junta(0.28, (varre_chiado(0.24, 4200, 900, 0.45) * onda(0.24, 0.25), 1.0), (desce(0.2, 900, 220, 14) * onda(0.2, 0.2), 0.3)), 0.1, 0.25)


def interfone(_):
    """Interfone de predio velho: dois toques com o motorzinho por baixo."""
    def toque(d):
        t = tempo(d)
        return np.tanh(2.5 * np.sin(TAU * 520 * t) * (0.55 + 0.45 * np.sign(np.sin(TAU * 27 * t)))) * onda(d, 0.1) ** 0.5
    return sala(faixa(junta(0.75, (toque(0.2), 0.8), (toque(0.36), 0.9, 0.27)), 350, 4200), 0.22, 0.5)


def buzina(_):
    """Buzina fina de moto, duas vezes."""
    def bi(d):
        t = tempo(d)
        return np.tanh(2 * (np.sin(TAU * 612 * t) + 0.8 * np.sin(TAU * 771 * t) + 0.4 * np.sin(TAU * 1224 * t))) * np.minimum(1, np.minimum(t / 0.006, (d - t) / 0.02))
    return sala(faixa(junta(0.4, (bi(0.09), 0.8), (bi(0.2), 0.8, 0.14)), 420, 5000), 0.16, 0.4)


def seringa(_):
    """Estalo do embolo e um assobio fino indo embora."""
    d = 0.34
    voa = np.sin(TAU * np.cumsum(np.geomspace(3100, 1500, int(d * TAXA))) / TAXA) * cai(d, 11, 0.01)
    return sala(junta(0.42, (chiado(0.03, 2000, 9000) * cai(0.03, 90), 0.9), (metal(0.12, 1900, 34), 0.4), (voa, 0.28, 0.02), (varre_chiado(d, 5200, 1700, 0.35) * cai(d, 9, 0.02), 0.8, 0.01)), 0.12, 0.25)


def vidro(_):
    """Frasco quebrando no chao: baque curto, cacos e liquido."""
    cacos = [(metal(0.35, f, 16 + i, (1, 2.32, 4.25, 6.63)), 0.34, 0.004 + i * 0.021) for i, f in enumerate((2350, 3180, 2790, 4100, 3520, 4700))]
    return sala(junta(0.7, (desce(0.12, 260, 90) * cai(0.12, 32), 0.8), (chiado(0.09, 2500, 11000) * cai(0.09, 38), 1.0), *cacos, (gotas(0.5, 18, 500, 1400), 0.35, 0.08)), 0.16, 0.4)


def gas(_):
    """Chiado grosso de cilindro abrindo, que afina no fim."""
    d = 0.9
    t = tempo(d)
    return sala(faixa(varre_chiado(d, 1400, 4200, 0.7) * (0.8 + 0.2 * np.sin(TAU * 21 * t)) * cai(d, 3.4, 0.03) + 0.4 * chiado(d, 250, 900) * cai(d, 6, 0.02), 200, 9000), 0.15, 0.4)


def batimento(_):
    """Picada e dois pares de batidas de coracao, o segundo mais rapido."""
    bate = lambda f: desce(0.2, f, 44, 24) * cai(0.2, 17)
    return sala(junta(0.95, (chiado(0.05, 1800, 7000) * cai(0.05, 60), 0.5), (bate(130), 1.0, 0.06), (bate(105), 0.75, 0.2), (bate(140), 1.1, 0.42), (bate(112), 0.85, 0.53),
                      (sobe(0.5, 220, 660) * onda(0.5, 0.8), 0.12, 0.3)), 0.14, 0.4)


def ferveu(_):
    """O veneno estourando no corpo: bolhas que apertam e um baque molhado."""
    return sala(junta(0.9, (gotas(0.3, 22, 260, 1100), 0.5), (desce(0.5, 210, 40, 18) * cai(0.5, 8), 1.1, 0.03), (np.tanh(3 * chiado(0.35, 200, 1700) * cai(0.35, 13)), 0.7, 0.03), (gotas(0.6, 20, 350, 900), 0.4, 0.14)), 0.2, 0.55)


def valvula(_):
    """Registro enferrujado girando duas vezes e a pressao subindo."""
    def gira(d, f):
        t = tempo(d)
        return np.tanh(3 * np.sin(TAU * np.cumsum(f * (1 + 0.25 * np.sin(TAU * 7 * t))) / TAXA) * chiado(d, 20, 300) * 6) * onda(d, 0.6)
    return sala(junta(1.0, (gira(0.2, 620), 0.5), (gira(0.26, 760), 0.6, 0.26), (metal(0.3, 540, 12), 0.5, 0.5), (varre_chiado(0.5, 700, 5200, 0.5) * onda(0.5, 0.9), 0.8, 0.46)), 0.2, 0.5)


def peteleco(_):
    """Unha no vidro, duas vezes."""
    return sala(junta(0.4, *[(metal(0.2, f, 26, (1, 2.4, 4.6)), 0.7, i * 0.11) for i, f in enumerate((2450, 2510))]), 0.16, 0.3)


def lata(f, dura=0.5, pressa=11):
    """Chapa grande: parciais tortas que batem umas nas outras, com um tranco de lata solta."""
    treme = 1 + 0.35 * np.sin(TAU * 23 * tempo(dura)) * np.exp(-tempo(dura) * 6)
    return metal(dura, f, pressa, (1, 1.47, 2.09, 2.56, 3.91, 5.32)) * treme


def porta(_):
    """Porta arrancada e arremessada: rangido curto, tranco e o ar cortado."""
    range_ = np.tanh(2.5 * sobe(0.1, 310, 620) * (0.6 + 0.4 * np.sin(TAU * 61 * tempo(0.1)))) * onda(0.1, 0.7)
    return sala(junta(0.6, (faixa(range_, 300, 4000), 0.35), (lata(210, 0.35, 15), 0.5, 0.08), (varre_chiado(0.4, 500, 1700, 0.6) * onda(0.4, 0.35), 0.9, 0.09)), 0.14, 0.3)


def lataria(_):
    """Lataria batendo e quicando uma vez."""
    return sala(junta(0.8, (desce(0.15, 190, 70) * cai(0.15, 28), 0.7), (lata(265, 0.55, 12), 0.7), (chiado(0.06, 900, 7000) * cai(0.06, 60), 0.9), (lata(330, 0.35, 19), 0.35, 0.17), (pedacos(0.4, 10, 1500, 6000), 0.3, 0.1)), 0.16, 0.4)


def ima(_):
    """Eletroima ligando: estalo, zumbido grosso que sobe e o ferro respondendo."""
    d = 0.6
    t = tempo(d)
    zumbe = np.tanh(2.2 * (np.sin(TAU * np.cumsum(58 + 60 * t / d) / TAXA * 2) + 0.5 * np.sin(TAU * np.cumsum(58 + 60 * t / d) / TAXA * 6))) * onda(d, 0.55)
    return sala(junta(0.75, (chiado(0.02, 1500, 9000) * cai(0.02, 120), 1.0), (faixa(zumbe, 80, 2600), 0.7), (varre_chiado(d, 3800, 900, 0.4) * onda(d, 0.7), 0.35), (pedacos(0.5, 14, 2500, 8000), 0.25, 0.08)), 0.14, 0.35)


def chapas(_):
    """Tres chapas chegando, uma atras da outra."""
    return sala(junta(0.8, *[(lata(f, 0.4, 16), 0.6, 0.11 * i) for i, f in enumerate((290, 350, 420))], *[(chiado(0.04, 1200, 8000) * cai(0.04, 80), 0.7, 0.11 * i) for i in range(3)]), 0.15, 0.35)


def chapa(_):
    """Golpe que morre na lata: sino feio e curto."""
    return sala(junta(0.55, (lata(480, 0.5, 13), 0.9), (chiado(0.05, 1500, 10000) * cai(0.05, 70), 1.1), (desce(0.12, 240, 90) * cai(0.12, 32), 0.7)), 0.15, 0.35)


def prensa(_):
    """Duas toneladas de lata no chao: tranco grave, amasso e pedacos soltos."""
    amassa = np.tanh(4 * chiado(0.6, 150, 1800) * (0.55 + 0.45 * np.sign(np.sin(TAU * 17 * tempo(0.6))))) * cai(0.6, 7)
    return sala(junta(1.5, (desce(1.1, 105, 27, 16) * cai(1.1, 4.5), 1.2), (amassa, 0.6), (chiado(0.1, 700, 9000) * cai(0.1, 35), 1.1), (lata(118, 1.0, 6), 0.6), (lata(226, 0.6, 10), 0.35, 0.05), (pedacos(1.2, 40, 800, 6000), 0.5, 0.1), (lata(410, 0.3, 20), 0.2, 0.42)), 0.24, 0.8)


def arame(f, dura=0.6):
    """Arame batido com a vareta: cheio de harmonicos, e a cabaca abrindo e fechando em cima dele."""
    t = tempo(dura)
    y = sum(np.sin(TAU * f * k * (1 + 0.0004 * k * k) * t + k) * np.exp(-t * (4 + 0.9 * k)) / k ** 0.6 for k in range(1, 15))
    abre = 0.5 + 0.5 * np.sin(TAU * 3.2 * t - 1.2)
    return faixa(y, 90, 900) * 0.9 + faixa(y, 700, 5200) * abre + chiado(dura, 1800, 6500) * cai(dura, 38) * 0.6


def caxixi(dura=0.12):
    """Sementes no cestinho."""
    return chiado(dura, 3800, 11000) * onda(dura, 0.35)


def berimbau(_):
    """Dom, dim: a nota solta, a nota presa, e o caxixi no meio."""
    return sala(junta(0.95, (arame(147, 0.55), 0.55), (caxixi(), 0.35, 0.0), (caxixi(0.09), 0.3, 0.13), (arame(165, 0.7), 0.6, 0.2), (caxixi(), 0.4, 0.2)), 0.16, 0.4)


def palma(k):
    """Muitas maos quase juntas."""
    return sum(np.pad(chiado(0.07, 700 * k, 3800 * k) * cai(0.07, 60), (int(a * TAXA), int((0.03 - a) * TAXA)))[:int(0.099 * TAXA)] for a in (0, 0.008, 0.015, 0.024))


def palmas(_):
    """A roda abre: tres palmas, o couro embaixo e o arame por cima."""
    partes = [(palma(k), 0.42, a) for a, k in ((0.0, 1.0), (0.17, 1.1), (0.34, 0.95))]
    return sala(junta(1.15, *partes, (desce(0.4, 130, 74, 22) * cai(0.4, 9), 0.9), (desce(0.4, 150, 90, 22) * cai(0.4, 10), 0.9, 0.34), (arame(147, 0.8), 0.5, 0.34), (caxixi(), 0.3, 0.17)), 0.2, 0.55)


def atabaque(_):
    """Mao aberta no couro grande."""
    return sala(junta(0.55, (desce(0.5, 165, 82, 26) * cai(0.5, 9), 1.0), (chiado(0.04, 500, 3600) * cai(0.04, 80), 0.9), (metal(0.25, 212, 20, (1, 1.6, 2.3)), 0.3)), 0.15, 0.4)


def varre(_):
    """Pe raspando a terra em meia volta."""
    return sala(junta(0.5, (varre_chiado(0.36, 700, 3400, 0.6) * onda(0.36, 0.55), 1.0), (pedacos(0.4, 26, 1200, 5000), 0.45, 0.08), (desce(0.2, 120, 60) * cai(0.2, 18), 0.4, 0.1)), 0.13, 0.3)


def perna(_):
    """Perna inteira girando perto do ouvido, com o pano da calca estalando no fim."""
    return sala(junta(0.55, (varre_chiado(0.4, 260, 1500, 0.65) * onda(0.4, 0.6), 1.0), (varre_chiado(0.2, 2600, 900, 0.5) * onda(0.2, 0.3), 0.45, 0.2), (chiado(0.025, 1200, 6500) * cai(0.025, 130), 0.5, 0.27)), 0.13, 0.3)


def quebrou(_):
    """A guarda se parte: madeira rachando em cima de um baque."""
    return sala(junta(0.8, (desce(0.4, 230, 52) * cai(0.4, 11), 1.0), (chiado(0.05, 900, 9000) * cai(0.05, 55), 1.3), (metal(0.16, 520, 34, (1, 1.7, 2.6, 3.9)), 0.7, 0.015), (pedacos(0.55, 24, 700, 4200), 0.6, 0.03), (aco(0.5, 1240, 9), 0.25)), 0.18, 0.5)


def guincho(_):
    """Assobio de dois dedos e o guindaste respondendo la em cima."""
    a = junta(0.4, (sobe(0.16, 1500, 2500) * onda(0.16, 0.6), 1.0), (sobe(0.2, 2300, 1700) * onda(0.2, 0.3), 1.0, 0.18))
    d = 0.55
    t = tempo(d)
    motor = np.tanh(2 * np.sin(TAU * np.cumsum(46 + 26 * t / d) / TAXA * 2)) * (0.7 + 0.3 * np.sin(TAU * 13 * t)) * onda(d, 0.6)
    return sala(junta(1.0, (a, 0.45), (faixa(motor, 70, 1800), 0.8, 0.36), (metal(0.4, 540, 12, (1, 1.5, 2.7)), 0.3, 0.4), (varre_chiado(0.4, 1800, 700, 0.3) * onda(0.4), 0.3, 0.4)), 0.18, 0.5)


# som: (receita, versoes, forca em dB dos 50 ms mais altos, para o volume de cada um na luta continuar o mesmo)
def parry_abre(_):
    """Energia acendendo: zumbido que sobe e fica vibrando, bem curto para nao cobrir o acerto."""
    d = 0.3
    t = tempo(d)
    zumbe = sobe(d, 320, 760) * (0.7 + 0.3 * np.sin(TAU * 38 * t)) + 0.4 * sobe(d, 640, 1530)
    return sala(junta(d, (zumbe * onda(d, 0.3), 0.8), (varre_chiado(0.16, 900, 6000, 0.4) * onda(0.16, 0.5), 0.5), (metal(0.24, 1760, 16, (1, 1.5, 2.01)), 0.18, 0.04)), 0.12, 0.25)


def parry_erra(_):
    """A mesma energia apagando: desce, abafa e solta o ar."""
    d = 0.3
    return sala(junta(d, (faixa(desce(d, 520, 130, 9), 60, 900) * cai(d, 9, 0.01), 0.9), (varre_chiado(d, 1500, 350, 0.5) * onda(d, 0.25), 0.55)), 0.1, 0.2)


def ritmo(_):
    return junta(0.07, (metal(0.07, 1900, 70), 0.5), (chiado(0.02, 3000, 9000) * cai(0.02, 200), 0.8))


# Golpes de combo (011). O som comeca com o golpe: o peso cai na hora da batida, depois do aviso.
def assopro(dura, de, ate):
    return varre_chiado(dura, de, ate) * onda(dura, 0.8)


def torto(dura, de, ate, pressa):
    """Grave torto das sombras: duas vozes quase iguais."""
    return np.tanh(2.2 * (desce(dura, de, ate, 14) + 0.7 * desce(dura, de * 1.06, ate * 1.09, 14))) * cai(dura, pressa, 0.004)


def tiro_seco(dura, fundo=60):
    return np.tanh(3 * chiado(dura, 120, 6000) * cai(dura, 26)) + 0.8 * desce(dura, 260, fundo, 30) * cai(dura, 14)


def ap_eco(_):
    soco = junta(0.3, (torto(0.3, 170, 60, 14), 1.0), (chiado(0.05, 900, 5000) * cai(0.05, 60), 0.7))
    return sala(junta(0.85, (assopro(0.15, 500, 1600), 0.5), (soco, 0.8, 0.15), (assopro(0.13, 900, 260), 0.6, 0.18), (soco, 1.0, 0.29)), 0.3, 0.6)


def ap_punho(_):
    return sala(junta(0.95, (sobe(0.17, 60, 260) * onda(0.17, 0.95), 0.7), (varre_chiado(0.17, 200, 3000) * onda(0.17, 0.95), 0.5), (torto(0.6, 210, 34, 6), 1.2, 0.17),
                      (varre_chiado(0.4, 3400, 300) * cai(0.4, 9), 0.8, 0.18)), 0.22, 0.6)


def ap_garra(_):
    return sala(junta(0.95, (gotas(0.22, 10, 120, 320), 0.6), (torto(0.25, 50, 90, 3), 0.6), (pedacos(0.35, 26, 300, 1900), 0.8, 0.2), (torto(0.4, 130, 45, 9), 1.0, 0.2),
                      (chiado(0.04, 1400, 7000) * cai(0.04, 80), 1.1, 0.29)), 0.2, 0.5)


def ap_braco(_):
    return sala(junta(1.35, (varre_chiado(0.27, 180, 900, 0.8) * onda(0.27, 0.9), 0.9), (sobe(0.27, 38, 110) * onda(0.27, 0.9), 0.9), (torto(0.95, 150, 26, 4), 1.4, 0.27),
                      (np.tanh(3 * chiado(0.45, 90, 900) * cai(0.45, 9)), 0.8, 0.27)), 0.25, 0.8)


def ap_gancho(_):
    t = tempo(0.42)
    return sala(junta(0.8, (torto(0.17, 70, 60, 4), 0.5), (sobe(0.42, 90, 720) * onda(0.42, 0.3) * (1 + 0.4 * np.sin(TAU * 31 * t)), 0.8, 0.14), (varre_chiado(0.38, 500, 4200) * onda(0.38, 0.3), 0.8, 0.15)), 0.25, 0.5)


def ap_baralho(_):
    folha = lambda k: junta(0.13, (varre_chiado(0.12, 2600 * k, 7000 * k, 0.4) * onda(0.12, 0.25), 1.0), (metal(0.12, 1300 * k, 45), 0.35))
    return sala(junta(0.65, (pedacos(0.12, 9, 2200, 5200, 160), 0.6), (folha(0.9), 0.8, 0.12), (folha(1.05), 0.9, 0.205), (folha(1.25), 1.1, 0.29)), 0.15, 0.35)


def ap_mergulho(_):
    return sala(junta(1.1, (desce(0.3, 900, 90, 9) * onda(0.3, 0.7), 0.6), (varre_chiado(0.3, 3000, 400) * onda(0.3, 0.7), 0.7), (torto(0.6, 120, 30, 6), 1.2, 0.3), (gotas(0.5, 16, 90, 300), 0.7, 0.34)), 0.25, 0.7)


def ar_coronha(_):
    return sala(junta(0.5, (assopro(0.15, 600, 1500), 0.5), (metal(0.12, 700, 40), 0.3), (desce(0.25, 260, 95) * cai(0.25, 20), 1.0, 0.15), (metal(0.3, 240, 20, (1, 1.9, 3.3)), 0.7, 0.15), (chiado(0.05, 900, 5000) * cai(0.05, 70), 1.0, 0.15)), 0.1, 0.25)


def ar_giro(_):
    t = tempo(0.5)
    volta = varre_chiado(0.5, 350, 1500, 0.7) * onda(0.5, 0.5) * (0.55 + 0.45 * np.sin(TAU * 7 * t))
    return sala(junta(0.95, (metal(0.2, 180, 16), 0.5), (volta, 1.1, 0.1), (np.tanh(2 * chiado(0.4, 200, 1800) * onda(0.4, 0.3)), 0.5, 0.12), (metal(0.5, 140, 9, (1, 1.6, 2.7)), 0.5, 0.24)), 0.15, 0.4)


def ar_queima_roupa(_):
    return sala(junta(1.2, (metal(0.06, 1500, 70), 0.6), (metal(0.06, 1100, 70), 0.7, 0.09), (tiro_seco(0.7, 40), 1.4, 0.2), (pedacos(0.35, 14, 1800, 5000, 90), 0.4, 0.45)), 0.2, 0.7)


def ar_racha(_):
    return sala(junta(1.3, (assopro(0.27, 250, 900), 0.8), (metal(0.8, 92, 6, (1, 1.51, 2.4, 3.9)), 0.8, 0.27), (desce(0.8, 140, 28, 16) * cai(0.8, 5), 1.4, 0.27), (pedacos(0.8, 60, 250, 2100), 0.9, 0.3)), 0.2, 0.7)


def ar_chave(_):
    return sala(junta(0.8, (pedacos(0.14, 12, 2400, 5200, 120), 0.5), (sobe(0.14, 260, 700) * onda(0.14, 0.8), 0.4, 0.05), (metal(0.55, 640, 8, (1, 2.3, 3.9, 6.1)), 1.0, 0.17), (chiado(0.04, 1500, 8000) * cai(0.04, 80), 1.0, 0.17)), 0.15, 0.4)


def ar_pistolas(_):
    pa = lambda k: junta(0.2, (np.tanh(3 * chiado(0.13, 500 * k, 8000) * cai(0.13, 42)), 1.0), (desce(0.12, 420 * k, 110) * cai(0.12, 30), 0.8))
    return sala(junta(0.75, (metal(0.05, 1700, 80), 0.5, 0.03), (pa(1.0), 1.0, 0.13), (pa(1.16), 1.0, 0.23), (assopro(0.1, 500, 1500), 0.6, 0.28), (desce(0.2, 220, 80) * cai(0.2, 22), 1.0, 0.33)), 0.18, 0.4)


def ar_coice(_):
    return sala(junta(1.1, (metal(0.06, 1300, 70), 0.6, 0.04), (tiro_seco(0.6, 48), 1.3, 0.17), (varre_chiado(0.3, 2400, 300) * onda(0.3, 0.4), 0.6, 0.2), (desce(0.35, 110, 40) * cai(0.35, 12), 0.9, 0.42)), 0.2, 0.6)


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
    "lanca": (lanca, 1, -10.5),
    "sino": (sino, 1, -14.0),
    "lobo": (lobo, 1, -9.0),
    "urso": (urso, 1, -8.0),
    "mordida": (mordida, 1, -9.0),
    "patada": (patada, 1, -6.5),
    "assobio": (assobio, 1, -13.0),
    "fera": (fera, 1, -6.5),
    "grave": (grave, 1, -5.0),
    "scratch": (scratch, 1, -10.0),
    "caixa": (caixa, 1, -9.0),
    "batida": (batida, 1, -9.5),
    "mudo": (mudo, 1, -9.0),
    "drop": (drop, 1, -4.5),
    "saque": (saque, 1, -9.0),
    "aparo": (aparo, 1, -7.5),
    "meialua": (meialua, 1, -11.0),
    "milcortes": (milcortes, 1, -8.0),
    "bainha": (bainha, 1, -11.0),
    "agarra": (agarra, 1, -8.0),
    "couro": (couro, 1, -8.0),
    "corrida": (corrida, 1, -8.5),
    "pisao": (pisao, 1, -5.0),
    "cravada": (cravada, 1, -3.8),
    "plateia": (plateia, 1, -13.0),
    "sineta": (sineta, 1, -11.0),
    "neon": (neon, 1, -11.0),
    "fita": (fita, 1, -9.0),
    "bipes": (bipes, 1, -13.0),
    "pino": (pino, 1, -12.0),
    "volta": (volta, 1, -9.0),
    "zunido": (zunido, 1, -11.0),
    "interfone": (interfone, 1, -12.0),
    "buzina": (buzina, 1, -13.0),
    "seringa": (seringa, 1, -12.0),
    "vidro": (vidro, 1, -10.0),
    "gas": (gas, 1, -12.0),
    "batimento": (batimento, 1, -8.5),
    "ferveu": (ferveu, 1, -6.0),
    "valvula": (valvula, 1, -9.0),
    "peteleco": (peteleco, 1, -15.0),
    "porta": (porta, 1, -11.0),
    "lataria": (lataria, 1, -10.0),
    "ima": (ima, 1, -10.0),
    "chapas": (chapas, 1, -11.0),
    "chapa": (chapa, 1, -8.0),
    "prensa": (prensa, 1, -3.8),
    "guincho": (guincho, 1, -9.0),
    "berimbau": (berimbau, 1, -10.0),
    "palmas": (palmas, 1, -9.0),
    "atabaque": (atabaque, 1, -8.0),
    "varre": (varre, 1, -11.0),
    "perna": (perna, 1, -10.0),
    "quebrou": (quebrou, 1, -6.0),
    "parry_abre": (parry_abre, 1, -13.0),
    "parry_erra": (parry_erra, 1, -14.0),
    "ritmo": (ritmo, 1, -17.0),
    "apostador_eco": (ap_eco, 1, -9.0),
    "apostador_punho": (ap_punho, 1, -7.0),
    "apostador_garra": (ap_garra, 1, -9.0),
    "apostador_braco": (ap_braco, 1, -5.0),
    "apostador_gancho": (ap_gancho, 1, -9.5),
    "apostador_baralho": (ap_baralho, 1, -11.0),
    "apostador_mergulho": (ap_mergulho, 1, -7.0),
    "arsenal_coronha": (ar_coronha, 1, -9.0),
    "arsenal_giro": (ar_giro, 1, -9.0),
    "arsenal_queima_roupa": (ar_queima_roupa, 1, -5.5),
    "arsenal_racha": (ar_racha, 1, -5.0),
    "arsenal_chave": (ar_chave, 1, -9.5),
    "arsenal_pistolas": (ar_pistolas, 1, -8.0),
    "arsenal_coice": (ar_coice, 1, -6.0),
}


## Pedacos comuns dos golpes de combo.
def baque(k=1.0, dura=0.4):
    """Pancada pesada: grave que cai, couro e um estalo."""
    return junta(dura, (desce(dura, 175 * k, 44 * k, 22) * cai(dura, 9), 1.0), (np.tanh(3 * chiado(dura * 0.7, 120, 900 * k) * cai(dura * 0.7, 16)), 0.5), (chiado(0.05, 1300, 8000) * cai(0.05, 60), 1.0))


def tapa(k=1.0):
    """Mao aberta: quase so estalo."""
    return junta(0.16, (chiado(0.09, 900 * k, 7000) * cai(0.09, 55), 1.2), (desce(0.14, 260 * k, 120 * k) * cai(0.14, 30), 0.7))


def fio(k=1.0, dura=0.3):
    """Lamina passando: assobio e um fio de metal."""
    return junta(dura, (varre_chiado(dura, 5200 * k, 900 * k, 0.5) * onda(dura, 0.18), 1.0), (metal(dura, 1500 * k, 14), 0.25, 0.01))


def zas(k=1.0, dura=0.2):
    """Perna ou braco cortando o vento."""
    return varre_chiado(dura, 600 * k, 2400 * k, 0.6) * onda(dura, 0.6)


def cai_no_chao(k=1.0, dura=0.8):
    return junta(dura, (desce(dura, 120 * k, 30, 16) * cai(dura, 6), 1.2), (np.tanh(3 * chiado(dura * 0.5, 90, 700) * cai(dura * 0.5, 10)), 0.6), (pedacos(dura, 34, 300, 2400), 0.6, 0.03))


def molhado(k=1.0, dura=0.35):
    """Tinta batendo: estalo mole e respingos."""
    return junta(dura, (chiado(0.12, 260 * k, 2200 * k) * cai(0.12, 26), 1.0), (desce(0.2, 240 * k, 80 * k) * cai(0.2, 18), 0.8), (gotas(dura, 14, 320 * k, 900 * k), 0.5, 0.03))


def rosna(dura, de=85, ate=60):
    """Garganta de bicho."""
    t = tempo(dura)
    voz = 2 * ((np.cumsum(np.geomspace(de, ate, len(t))) / TAXA) % 1) - 1
    return faixa(np.tanh(2.5 * voz * (1 + 0.8 * np.sin(TAU * 27 * t))) + 0.4 * chiado(dura, 300, 1800), 90, 1500) * onda(dura, 0.6)


def grave_da_caixa(k=1.0, dura=0.5):
    """O grave da caixa de som."""
    return np.tanh(1.8 * desce(dura, 150 * k, 46 * k, 20) * cai(dura, 7))


def nota(freq, dura=0.2, pressa=14):
    """Teclado aceso, de duas vozes."""
    t = tempo(dura)
    return (np.sign(np.sin(TAU * freq * t)) * 0.4 + np.sin(TAU * freq * 2.005 * t) * 0.6) * cai(dura, pressa, 0.004)


def rodinhas(dura, k=1.0):
    t = tempo(dura)
    return chiado(dura, 900 * k, 4200 * k) * onda(dura, 0.6) * (0.5 + 0.5 * np.abs(np.sin(TAU * 26 * k * t)))


def zumbido(dura, freq=100):
    """Eletricidade."""
    t = tempo(dura)
    return np.tanh(4 * np.sin(TAU * freq * t)) * (0.4 + 0.6 * np.abs(chiado(dura, 8, 60))) + 0.5 * chiado(dura, 2500, 9000) * (np.abs(chiado(dura, 20, 90)) > 0.35)


def fogareu(dura):
    return varre_chiado(dura, 300, 1500, 0.8) * onda(dura, 0.4) + 0.5 * pedacos(dura, 20, 900, 4000)


# Golpes de combo dos outros dez. O segundo numero de cada parte e o passo em que a batida vale, em segundos.
COMBOS = {
    # Ronin: quase so lamina e silencio.
    "ronin_luz": (lambda: (0.8, (sobe(0.15, 700, 2100) * onda(0.15, 0.95), 0.2), (fio(0.9, 0.45), 1.2, 0.15), (metal(0.5, 1960, 7, (1, 1.5, 2.01)), 0.3, 0.17)), 0.25, 0.6, -9.0),
    "ronin_relampago": (lambda: (1.0, (metal(0.08, 2100, 60), 0.4, 0.14), (fio(1.35, 0.2), 1.3, 0.25), (chiado(0.05, 2500, 12000) * cai(0.05, 70), 1.2, 0.25), (desce(0.4, 150, 45) * cai(0.4, 10), 0.8, 0.26), (metal(0.12, 900, 40), 0.7, 0.62), (baque(1.6, 0.1), 0.3, 0.66)), 0.25, 0.6, -7.0),
    "ronin_estocada": (lambda: (0.7, (assopro(0.2, 500, 2600), 0.5), (fio(1.6, 0.16), 1.2, 0.2), (tapa(0.8), 0.8, 0.22), (metal(0.35, 2400, 12), 0.3, 0.22)), 0.16, 0.4, -9.0),
    "ronin_silencio": (lambda: (1.6, (metal(0.33, 3100, 5, (1, 1.01)), 0.12), (fio(0.6, 0.5), 1.3, 0.33), (cai_no_chao(0.9, 1.0), 1.0, 0.36), (metal(1.0, 1175, 4, (1, 1.5, 2.02)), 0.25, 0.36)), 0.3, 0.9, -5.5),
    "ronin_lua": (lambda: (0.8, (fio(0.75, 0.4)[::-1] * 0.4, 0.5), (sobe(0.4, 420, 1900) * onda(0.4, 0.3), 0.3, 0.16), (fio(1.1, 0.4), 1.1, 0.16)), 0.25, 0.55, -9.5),
    "ronin_cruz": (lambda: (0.6, (fio(1.0, 0.2), 1.0, 0.13), (fio(1.25, 0.24), 1.1, 0.23), (metal(0.3, 1760, 13), 0.3, 0.24)), 0.16, 0.4, -9.5),
    "ronin_ponta": (lambda: (1.0, (assopro(0.3, 2600, 700), 0.6), (metal(0.6, 880, 8, (1, 2.4, 4.1)), 0.6, 0.32), (cai_no_chao(1.1, 0.6), 1.0, 0.32)), 0.22, 0.6, -7.0),
    # Campea: carne, lona e gente.
    "campea_cotovelo": (lambda: (0.55, (zas(0.8, 0.16), 0.5), (baque(1.1), 1.2, 0.15), (tapa(0.7), 0.6, 0.15)), 0.18, 0.5, -7.5),
    "campea_tapao": (lambda: (0.9, (zas(0.7, 0.2), 0.5), (tapa(1.2), 1.2, 0.2), (tapa(1.05), 1.1, 0.207), (metal(0.5, 620, 9, (1, 1.7)), 0.12, 0.2), (chiado(0.6, 500, 2600) * onda(0.6, 0.3), 0.25, 0.28)), 0.35, 0.8, -7.0),
    "campea_cabeca": (lambda: (0.6, (zas(0.6, 0.2), 0.5), (baque(1.5, 0.3), 1.2, 0.2), (metal(0.25, 330, 22, (1, 1.4, 2.3)), 0.6, 0.2)), 0.2, 0.5, -7.0),
    "campea_ombro": (lambda: (1.2, (faixa(chiado(0.25, 200, 1200), 200, 900) * onda(0.25, 0.8), 0.4), (zas(0.45, 0.4), 1.0, 0.24), (chiado(0.8, 500, 2600) * onda(0.8, 0.35), 0.35, 0.35), (baque(0.7, 0.4), 0.5, 0.27)), 0.3, 0.8, -7.0),
    "campea_alto": (lambda: (0.9, (zas(0.5, 0.42), 0.9, 0.12), (sobe(0.45, 180, 760) * onda(0.45, 0.4), 0.35, 0.16), (baque(1.0, 0.3), 0.8, 0.16), (chiado(0.5, 600, 2800) * onda(0.5, 0.4), 0.25, 0.3)), 0.28, 0.6, -8.0),
    "campea_tapas": (lambda: (0.45, (tapa(1.1), 1.0, 0.14), (tapa(0.9), 1.2, 0.24)), 0.2, 0.4, -9.0),
    "campea_voador": (lambda: (1.1, (zas(0.5, 0.3), 0.7), (baque(0.8, 0.6), 1.3, 0.32), (chiado(0.05, 300, 1600) * cai(0.05, 40), 1.0, 0.32), (metal(0.6, 118, 8, (1, 1.8, 2.9)), 0.5, 0.33)), 0.25, 0.7, -5.5),
    # Sucateiro: ferro velho.
    "sucateiro_fechado": (lambda: (0.8, (pedacos(0.14, 10, 1500, 4500, 90), 0.7), (metal(0.6, 210, 11, (1, 1.62, 2.7, 4.3)), 1.0, 0.15), (baque(1.0), 1.0, 0.15)), 0.2, 0.5, -7.0),
    "sucateiro_cabecada": (lambda: (0.9, (np.sin(TAU * 58 * tempo(0.27)) * onda(0.27, 0.9) + 0.4 * sobe(0.27, 90, 380) * onda(0.27, 0.9), 0.7), (metal(0.4, 390, 14, (1, 1.5, 2.6)), 0.8, 0.27), (baque(1.5, 0.3), 1.1, 0.27)), 0.2, 0.5, -7.0),
    "sucateiro_sucata": (lambda: (1.0, (metal(0.15, 170, 14), 0.3), (metal(0.7, 300, 7, (1, 1.37, 2.2, 3.4, 5.2)), 1.0, 0.2), (chiado(0.06, 1500, 9000) * cai(0.06, 55), 1.1, 0.2), (pedacos(0.6, 22, 1200, 5000, 70), 0.8, 0.26)), 0.22, 0.6, -6.5),
    "sucateiro_motor": (lambda: (1.6, (faixa(np.sign(np.sin(TAU * np.cumsum(np.geomspace(22, 46, int(0.3 * TAXA))) / TAXA)), 40, 700) * onda(0.3, 0.85), 0.6), (cai_no_chao(0.8, 1.2), 1.4, 0.3), (metal(0.9, 98, 6, (1, 1.7, 2.6, 4.4)), 0.9, 0.3), (pedacos(0.7, 26, 900, 4200), 0.6, 0.38)), 0.25, 0.8, -4.5),
    "sucateiro_guindaste": (lambda: (1.0, *[(metal(0.09, 900 + 60 * i, 55), 0.5, 0.05 + 0.055 * i) for i in range(9)], (cai_no_chao(1.2, 0.5), 0.7, 0.16), (metal(0.5, 260, 9, (1, 1.9, 3.1)), 0.8, 0.18)), 0.2, 0.5, -7.5),
    "sucateiro_calota": (lambda: (0.75, (metal(0.45, 520, 9, (1, 2.1, 3.3, 5.1)), 0.9, 0.14), (tapa(0.9), 0.7, 0.14), (metal(0.5, 610, 8, (1, 2.1, 3.3, 5.1)), 1.0, 0.24), (tapa(1.0), 0.8, 0.24)), 0.18, 0.4, -9.5),
    "sucateiro_queda": (lambda: (1.2, (np.sin(TAU * 62 * tempo(0.3)) * onda(0.3, 0.9), 0.7), (cai_no_chao(0.9, 0.8), 1.2, 0.32), (metal(0.7, 150, 7, (1, 1.6, 2.7)), 0.7, 0.32), (pedacos(0.6, 18, 1300, 5000, 70), 0.7, 0.5)), 0.22, 0.7, -5.5),
    # Elementalista: um elemento por golpe.
    "elementos_fogo": (lambda: (0.8, (fogareu(0.2), 0.5), (fogareu(0.55), 1.2, 0.15), (baque(0.9, 0.3), 0.8, 0.15)), 0.16, 0.5, -7.5),
    "elementos_agua": (lambda: (0.95, (varre_chiado(0.7, 350, 2200, 0.7) * onda(0.7, 0.35), 1.1, 0.05), (gotas(0.6, 26, 360, 900), 0.6, 0.22), (desce(0.3, 220, 70) * cai(0.3, 11), 0.6, 0.2)), 0.18, 0.5, -8.5),
    "elementos_pedra": (lambda: (1.2, (baque(0.9, 0.25), 0.7, 0.05), (np.tanh(3 * chiado(0.7, 45, 320) * onda(0.7, 0.2)), 0.9, 0.2), (cai_no_chao(1.0, 0.9), 1.0, 0.22), (pedacos(0.8, 60, 300, 2200), 0.7, 0.24)), 0.2, 0.6, -6.0),
    "elementos_punho": (lambda: (1.2, (pedacos(0.26, 34, 300, 1800), 0.9), (baque(0.65, 0.6), 1.4, 0.27), (pedacos(0.7, 46, 260, 2400), 1.0, 0.28)), 0.2, 0.7, -5.0),
    "elementos_coluna": (lambda: (1.0, (varre_chiado(0.85, 260, 2100, 0.5) * onda(0.85, 0.45) * (0.6 + 0.4 * np.sin(TAU * 9 * tempo(0.85))[:len(tempo(0.85))]), 1.2, 0.05), (sobe(0.6, 150, 620) * onda(0.6, 0.4), 0.3, 0.14)), 0.2, 0.6, -8.5),
    "elementos_vento": (lambda: (0.65, (zas(1.1, 0.16), 0.8, 0.09), (zas(1.35, 0.16), 0.9, 0.17), (zas(0.8, 0.3), 1.2, 0.25)), 0.16, 0.4, -10.0),
    "elementos_cometa": (lambda: (1.3, (desce(0.35, 1100, 180, 6) * onda(0.35, 0.7), 0.3), (fogareu(0.4), 0.9), (cai_no_chao(0.8, 0.9), 1.3, 0.32), (fogareu(0.7), 0.9, 0.32)), 0.22, 0.7, -5.5),
    # Tinta: tudo molhado.
    "tinta_tapas": (lambda: (0.55, (zas(0.9, 0.14), 0.4), (tapa(1.0), 0.8, 0.15), (molhado(1.1), 1.0, 0.15)), 0.12, 0.35, -8.5),
    "tinta_mao": (lambda: (0.7, (varre_chiado(0.18, 300, 1300, 0.8) * onda(0.18, 0.8), 0.6), (molhado(0.8), 1.1, 0.17), (gotas(0.4, 12, 200, 500), 0.6, 0.22), (desce(0.3, 130, 60) * cai(0.3, 9, 0.02), 0.7, 0.18)), 0.14, 0.4, -8.0),
    "tinta_pincel": (lambda: (0.85, (varre_chiado(0.55, 1800, 500, 0.7) * onda(0.55, 0.4), 1.0, 0.12), (molhado(0.9, 0.5), 0.9, 0.24), (gotas(0.5, 24, 400, 1000), 0.6, 0.28)), 0.14, 0.4, -8.0),
    "tinta_carimbo": (lambda: (1.1, (zas(0.5, 0.25), 0.5), (cai_no_chao(1.0, 0.6), 0.9, 0.27), (tapa(0.6), 1.1, 0.27), (molhado(0.55, 0.7), 1.3, 0.27)), 0.2, 0.6, -5.5),
    "tinta_jato": (lambda: (0.95, (gotas(0.18, 10, 150, 400), 0.35), (molhado(0.8, 0.3), 0.9, 0.17), (varre_chiado(0.6, 400, 2600, 0.8) * cai(0.6, 5, 0.02), 1.4, 0.17), (sobe(0.3, 120, 480) * onda(0.3, 0.3), 0.5, 0.17), (gotas(0.6, 22, 380, 1000), 0.5, 0.3)), 0.15, 0.45, -8.0),
    "tinta_cores": (lambda: (0.7, (molhado(0.9, 0.2), 0.9, 0.14), (molhado(1.15, 0.2), 0.9, 0.23), (molhado(1.45, 0.4), 1.1, 0.31)), 0.14, 0.35, -9.0),
    "tinta_gota": (lambda: (1.1, (desce(0.3, 700, 200, 6) * onda(0.3, 0.7), 0.4), (molhado(0.5, 0.75), 1.4, 0.32), (desce(0.5, 110, 38) * cai(0.5, 7), 1.0, 0.32), (gotas(0.6, 30, 300, 900), 0.6, 0.38)), 0.18, 0.5, -6.0),
    # Invocadora: bicho.
    "invocadora_lanca": (lambda: (0.6, (metal(0.12, 420, 30, (1, 1.9)), 0.3), (assopro(0.15, 500, 2400), 0.5), (tapa(0.7), 1.0, 0.15), (metal(0.3, 540, 16, (1, 2.3, 3.8)), 0.4, 0.15), (zas(1.4, 0.14), 0.7, 0.13)), 0.15, 0.4, -9.0),
    "invocadora_mordida": (lambda: (0.7, (rosna(0.17, 110, 140), 0.45), (chiado(0.05, 1200, 7000) * cai(0.05, 55), 1.7, 0.17), (metal(0.12, 700, 50, (1, 1.6)), 0.8, 0.17), (baque(1.4, 0.15), 0.6, 0.17), (rosna(0.35, 120, 70), 0.7, 0.19)), 0.18, 0.45, -8.0),
    "invocadora_patada": (lambda: (0.9, (rosna(0.22, 60, 75), 0.9), (zas(0.6, 0.25), 0.8, 0.14), (baque(0.75, 0.5), 1.2, 0.2), (pedacos(0.2, 14, 900, 3500, 90), 0.6, 0.2)), 0.2, 0.55, -6.5),
    "invocadora_patas": (lambda: (1.4, (rosna(0.3, 48, 70), 1.0), (cai_no_chao(0.75, 1.0), 1.4, 0.27), (baque(0.65, 0.6), 1.0, 0.285), (rosna(0.6, 70, 42), 0.5, 0.4)), 0.24, 0.8, -4.8),
    "invocadora_chifres": (lambda: (0.9, (rosna(0.2, 70, 110), 0.8), (metal(0.5, 480, 11, (1, 1.5, 2.7)), 0.6, 0.17), (baque(1.1, 0.3), 0.9, 0.17), (sobe(0.4, 160, 520) * onda(0.4, 0.3), 0.4, 0.17)), 0.2, 0.5, -7.5),
    "invocadora_garras": (lambda: (0.6, *[(fio(k, 0.13), v, q) for k, v, q in ((0.8, 0.8, 0.14), (0.95, 0.9, 0.23), (0.7, 1.1, 0.31))], (pedacos(0.35, 22, 1200, 4500, 90), 0.5, 0.14)), 0.15, 0.4, -9.5),
    "invocadora_perna": (lambda: (1.1, (rosna(0.3, 130, 80), 0.9), (chiado(0.04, 1200, 7000) * cai(0.04, 80), 0.9, 0.17), (cai_no_chao(0.9, 0.7), 1.2, 0.32), (rosna(0.4, 90, 55), 0.6, 0.4)), 0.2, 0.6, -6.5),
    # DJ: cada golpe e um pedaco de musica.
    "dj_tapas": (lambda: (0.8, (sobe(0.15, 200, 900) * onda(0.15, 0.95), 0.3), (grave_da_caixa(1.1), 1.2, 0.15), (tapa(1.1), 0.7, 0.15), (nota(330, 0.5, 6), 0.3, 0.15), (nota(494, 0.5, 6), 0.25, 0.15)), 0.2, 0.5, -7.5),
    "dj_disco": (lambda: (0.8, (faixa(2 * ((np.cumsum(np.interp(tempo(0.17), (0, 0.08, 0.17), (300, 1100, 200))) / TAXA) % 1) - 1, 350, 3800), 0.5), (zas(1.6, 0.2), 0.7, 0.16), (tapa(1.3), 0.9, 0.18), (metal(0.25, 990, 20), 0.4, 0.18), (tapa(1.0), 1.0, 0.35), (metal(0.25, 740, 20), 0.4, 0.35)), 0.16, 0.4, -8.5),
    "dj_grave": (lambda: (1.2, (grave_da_caixa(0.7, 1.0), 1.5, 0.2), (np.sin(TAU * 41 * tempo(0.8)) * cai(0.8, 4, 0.02), 0.8, 0.22), (cai_no_chao(0.8, 0.5), 0.5, 0.2)), 0.18, 0.6, -5.0),
    "dj_caixa": (lambda: (1.2, (sobe(0.26, 110, 440) * onda(0.26, 0.95), 0.4), (baque(0.8, 0.5), 1.2, 0.27), (grave_da_caixa(0.9, 0.7), 1.0, 0.27), (np.tanh(4 * nota(1480, 0.35, 6)), 0.18, 0.3), (pedacos(0.4, 14, 1300, 4200), 0.5, 0.3)), 0.2, 0.6, -5.5),
    "dj_volume": (lambda: (0.85, *[(nota(f, 0.22, 12), 0.45, 0.12 + 0.045 * i) for i, f in enumerate((262, 330, 392, 523, 659, 784))], (grave_da_caixa(1.2, 0.35), 1.0, 0.17)), 0.22, 0.5, -8.0),
    "dj_notas": (lambda: (0.75, *[(junta(0.3, (nota(f, 0.3, 9), 0.5), (tapa(k), 0.6)), 1.0, q) for f, k, q in ((523, 1.0, 0.14), (659, 1.15, 0.23), (988, 1.3, 0.31))]), 0.2, 0.45, -9.5),
    "dj_voador": (lambda: (1.2, (faixa(2 * ((np.cumsum(np.geomspace(1400, 160, int(0.32 * TAXA))) / TAXA) % 1) - 1, 300, 3500) * onda(0.32, 0.6), 0.4), (grave_da_caixa(0.8, 0.8), 1.3, 0.32), (tapa(0.8), 0.7, 0.32), (nota(196, 0.6, 5), 0.3, 0.32)), 0.2, 0.6, -5.8),
    # Entregadora: rodinha, neon e mochila.
    "entregadora_rodas": (lambda: (0.6, (rodinhas(0.4, 1.2), 0.6), (tapa(1.2), 0.9, 0.15), (tapa(1.0), 1.1, 0.25), (metal(0.15, 1250, 30), 0.3, 0.25)), 0.13, 0.35, -9.0),
    "entregadora_piao": (lambda: (0.85, (rodinhas(0.6, 1.5) , 1.0, 0.08), (zas(1.0, 0.18), 0.7, 0.19), (zas(1.2, 0.18), 0.7, 0.28), (baque(1.2, 0.3), 0.9, 0.2)), 0.15, 0.4, -8.0),
    "entregadora_mochila": (lambda: (0.65, (zas(0.7, 0.22), 0.8), (baque(1.0, 0.35), 1.1, 0.17), (pedacos(0.3, 16, 400, 2200), 0.7, 0.18), (metal(0.1, 1600, 50), 0.3, 0.17)), 0.14, 0.4, -7.5),
    "entregadora_atropelo": (lambda: (1.0, (rodinhas(0.27, 1.8), 0.8), (sobe(0.27, 160, 800) * onda(0.27, 0.95), 0.3), (varre_chiado(0.4, 3600, 500) * onda(0.4, 0.2), 1.0, 0.26), (baque(1.0, 0.4), 1.2, 0.28)), 0.18, 0.5, -6.0),
    "entregadora_rampa": (lambda: (0.8, (rodinhas(0.2, 1.0), 0.8), (metal(0.35, 230, 14, (1, 1.8, 3.1)), 0.7, 0.15), (sobe(0.4, 300, 1300) * onda(0.4, 0.3), 0.3, 0.17), (tapa(0.9), 0.9, 0.17)), 0.17, 0.45, -8.0),
    "entregadora_pedalada": (lambda: (0.65, (rodinhas(0.5, 1.6), 0.5, 0.08), *[(tapa(1.0 + 0.1 * i), 0.8 + 0.1 * i, 0.14 + 0.083 * i) for i in range(4)]), 0.13, 0.35, -9.5),
    "entregadora_patins": (lambda: (1.0, (zas(1.0, 0.3), 0.6), (baque(1.1, 0.35), 1.1, 0.32), (rodinhas(0.45, 2.0), 0.9, 0.33), (metal(0.3, 1050, 16), 0.3, 0.32)), 0.16, 0.45, -7.0),
    # Medica: vidro, agulha e choque.
    "medica_bisturi": (lambda: (0.5, (fio(1.7, 0.22), 1.1, 0.14), (metal(0.35, 3300, 12, (1, 1.5)), 0.25, 0.15)), 0.12, 0.35, -10.5),
    "medica_injecao": (lambda: (0.75, (metal(0.06, 2400, 70), 0.4, 0.05), (tapa(1.4), 0.7, 0.17), (varre_chiado(0.4, 2600, 900, 0.5) * onda(0.4, 0.3), 0.7, 0.2), (gotas(0.35, 9, 700, 1500), 0.5, 0.26)), 0.12, 0.35, -10.0),
    "medica_gas": (lambda: (1.2, (metal(0.3, 2300, 18, (1, 1.42, 2.3, 3.1)), 0.6, 0.22), (pedacos(0.3, 24, 2600, 9000, 90), 0.9, 0.22), (chiado(0.9, 500, 5200) * onda(0.9, 0.2), 0.8, 0.24)), 0.17, 0.5, -8.0),
    "medica_choque": (lambda: (0.9, (sobe(0.21, 900, 4200) * onda(0.21, 0.95), 0.2), (zumbido(0.45), 0.7, 0.22), (baque(1.1, 0.35), 1.1, 0.22), (chiado(0.06, 2000, 12000) * cai(0.06, 50), 1.2, 0.22)), 0.16, 0.45, -7.0),
    "medica_seringa": (lambda: (0.85, (gotas(0.16, 8, 300, 700), 0.6), (cai_no_chao(1.3, 0.4), 0.7, 0.17), (varre_chiado(0.4, 700, 3400, 0.6) * onda(0.4, 0.3), 0.9, 0.17), (metal(0.4, 1320, 12), 0.4, 0.17)), 0.17, 0.45, -8.0),
    "medica_tres": (lambda: (0.6, (metal(0.08, 2900, 60), 0.4), (fio(1.5, 0.12), 0.8, 0.14), (fio(1.7, 0.12), 0.8, 0.23), *[(fio(1.9 + 0.2 * i, 0.12), 0.7, 0.31 + 0.02 * i) for i in range(3)]), 0.13, 0.35, -10.5),
    "medica_agulha": (lambda: (1.1, (desce(0.3, 1500, 500, 6) * onda(0.3, 0.7), 0.3), (metal(0.4, 980, 12), 0.5, 0.32), (cai_no_chao(1.1, 0.6), 1.0, 0.32), (varre_chiado(0.5, 2400, 700, 0.6) * onda(0.5, 0.2), 0.7, 0.36)), 0.17, 0.5, -7.0),
    # Capoeirista: atabaque, berimbau e pe na terra.
    "capoeirista_giros": (lambda: (0.65, (zas(0.8, 0.18), 0.8, 0.06), (tapa(0.8), 0.9, 0.15), (zas(1.0, 0.18), 0.8, 0.18), (tapa(0.95), 1.0, 0.27), (caxixi(), 0.4, 0.15), (caxixi(), 0.4, 0.27)), 0.14, 0.35, -9.0),
    "capoeirista_volta": (lambda: (0.85, (varre_chiado(0.5, 500, 2200, 0.6) * onda(0.5, 0.45), 1.1), (baque(1.0, 0.35), 1.1, 0.2), (arame(147, 0.5), 0.35, 0.2)), 0.16, 0.4, -7.5),
    "capoeirista_pes": (lambda: (0.7, (zas(0.7, 0.18), 0.6), (baque(1.2, 0.3), 1.0, 0.18), (baque(1.0, 0.3), 0.9, 0.2), (desce(0.4, 165, 82, 26) * cai(0.4, 9), 0.7, 0.18)), 0.15, 0.4, -7.5),
    "capoeirista_mortal": (lambda: (1.0, (zas(0.6, 0.35), 0.8, 0.12), (arame(196, 0.4), 0.4, 0.05), (baque(0.9, 0.4), 1.2, 0.27), (pedacos(0.4, 24, 900, 4000), 0.5, 0.3)), 0.17, 0.5, -6.8),
    "capoeirista_bananeira": (lambda: (0.8, (caxixi(), 0.5), (zas(0.9, 0.3), 0.9, 0.12), (tapa(0.8), 1.0, 0.17), (arame(165, 0.5), 0.5, 0.17), (arame(220, 0.45), 0.4, 0.26)), 0.17, 0.45, -8.5),
    "capoeirista_parafuso": (lambda: (0.65, *[(junta(0.2, (zas(0.9 + 0.15 * i, 0.14), 0.7), (tapa(0.9 + 0.1 * i), 0.8, 0.05)), 1.0, 0.09 + 0.083 * i) for i in range(3)], (caxixi(), 0.4, 0.31)), 0.14, 0.35, -9.5),
    "capoeirista_calcanhar": (lambda: (1.0, (zas(0.6, 0.3), 0.8), (baque(0.8, 0.45), 1.2, 0.32), (desce(0.5, 150, 74, 26) * cai(0.5, 8), 0.8, 0.32), (pedacos(0.5, 34, 700, 3800), 0.6, 0.33)), 0.18, 0.5, -6.0),
}


def urro(dura, notas, fundo=1.0):
    """Garganta da fera da Maldita: dois rosnados fora de tom e o ar rasgando."""
    return junta(dura, (garganta(dura, notas, ((340 * fundo, 1.0), (820 * fundo, 0.8), (1900, 0.35)), 0.6, 31) * onda(dura, 0.3), 1.0),
                 (garganta(dura, [n * 0.52 for n in notas], ((210 * fundo, 1.0), (560, 0.6)), 0.7, 23) * onda(dura, 0.35), 0.8), (chiado(dura, 700, 4200) * onda(dura, 0.25), 0.22))


def unha(k=1.0, dura=0.22):
    """Tres garras rasgando o ar, uma logo depois da outra."""
    return junta(dura, *[(varre_chiado(dura * 0.7, 3600 * k * (1 + 0.15 * i), 700 * k, 0.45) * onda(dura * 0.7, 0.2), 0.7, 0.018 * i) for i in range(3)])


def elos(dura, quantos=9):
    """Corrente de ferro correndo."""
    return junta(dura, *[(metal(0.07, float(sorte.uniform(1500, 3400)), 60, (1, 1.47, 2.3)), 0.5 + 0.3 * sorte.random(), dura * 0.75 * i / quantos) for i in range(quantos)])


# Maldita (013): primeiro os poderes das duas formas, depois os golpes de combo.
COMBOS.update({
    "rasgo": (lambda: (0.7, (unha(0.8, 0.36), 1.2), (fogareu(0.5), 0.8, 0.05), (desce(0.3, 220, 70) * cai(0.3, 12), 0.5)), 0.18, 0.45, -8.0),
    "coice": (lambda: (0.7, (zas(0.7, 0.2), 0.8), (baque(0.95, 0.4), 1.2, 0.08), (pedacos(0.35, 20, 400, 2600), 0.5, 0.12)), 0.15, 0.4, -7.0),
    "surto": (lambda: (1.7, (urro(1.1, (70, 120, 210, 230, 150, 80)), 1.2, 0.1), (cai_no_chao(0.8, 0.9), 1.1, 0.12), (fogareu(0.9), 0.7, 0.1), (metal(0.3, 640, 14), 0.4, 0.12)), 0.28, 0.9, -4.5),
    "voltar": (lambda: (0.9, (assopro(0.5, 2200, 500), 1.0), (garganta(0.4, (190, 150, 90), ((600, 1.0), (1200, 0.6)), 0.3, 30) * onda(0.4, 0.3), 0.6), (elos(0.4, 5), 0.3, 0.2)), 0.2, 0.6, -11.0),
    "bote": (lambda: (0.6, (urro(0.4, (110, 170, 120), 1.2), 0.9), (zas(0.6, 0.35), 1.0, 0.05)), 0.15, 0.4, -8.0),
    "uivo": (lambda: (1.9, (garganta(1.4, (180, 330, 420, 410, 380, 240), ((560, 1.0), (1180, 0.7), (2300, 0.25)), 0.22, 27) * onda(1.4, 0.35), 1.1), (garganta(1.4, (90, 165, 210, 205, 190, 120), ((330, 1.0), (800, 0.5)), 0.4, 21) * onda(1.4, 0.35), 0.6)), 0.4, 1.2, -6.5),
    "boca_abre": (lambda: (1.0, (rosna(0.9, 48, 92), 1.0), (pedacos(0.8, 34, 200, 1800, 40), 0.7), (sobe(0.8, 40, 120) * onda(0.8, 0.9), 0.5)), 0.2, 0.6, -9.0),
    "boca_fecha": (lambda: (1.2, (baque(0.7, 0.6), 1.3), (chiado(0.04, 1200, 9000) * cai(0.04, 90), 1.3), (metal(0.25, 880, 22, (1, 1.37, 2.2)), 0.5), (cai_no_chao(0.9, 0.8), 0.8, 0.02), (pedacos(0.5, 30, 900, 5000), 0.5, 0.03)), 0.24, 0.7, -4.0),
    "maldita_unhadas": (lambda: (0.6, (unha(1.1), 1.0, 0.09), (tapa(1.1), 0.6, 0.14), (unha(1.25), 1.0, 0.19), (tapa(1.25), 0.7, 0.24)), 0.13, 0.35, -9.0),
    "maldita_chicotada": (lambda: (0.8, (elos(0.24, 8), 0.7), (zas(1.2, 0.16), 0.9, 0.1), (chiado(0.03, 2200, 12000) * cai(0.03, 110), 1.5, 0.21), (metal(0.3, 1320, 18), 0.6, 0.21), (elos(0.35, 7), 0.5, 0.28)), 0.2, 0.5, -7.0),
    "maldita_casaco": (lambda: (0.6, (assopro(0.3, 300, 1500), 1.2), (tapa(0.55), 1.1, 0.2), (chiado(0.16, 200, 900) * cai(0.16, 18), 0.8, 0.2)), 0.13, 0.35, -8.5),
    "maldita_cabecada": (lambda: (0.6, (zas(0.6, 0.14), 0.6, 0.04), (baque(1.35, 0.3), 1.2, 0.17), (metal(0.12, 420, 34, (1, 1.6)), 0.6, 0.17)), 0.13, 0.35, -7.0),
    "maldita_bota": (lambda: (0.7, (zas(0.9, 0.22), 0.9, 0.04), (baque(1.1, 0.35), 1.1, 0.17), (metal(0.2, 1750, 26), 0.35, 0.17)), 0.15, 0.4, -7.5),
    "maldita_arranhao": (lambda: (0.5, (unha(0.95, 0.28), 1.1, 0.08), (tapa(0.9), 0.7, 0.14)), 0.13, 0.35, -9.0),
    "maldita_salto": (lambda: (1.0, (zas(0.7, 0.28), 0.7), (cai_no_chao(1.1, 0.7), 1.2, 0.3), (metal(0.25, 900, 20), 0.35, 0.3)), 0.17, 0.5, -6.0),
    "maldita_fera_despedaca": (lambda: (0.8, (rosna(0.6, 95, 70), 0.6), *[(unha(0.7 + 0.08 * i, 0.24), 1.0, 0.1 + 0.1 * i) for i in range(3)], *[(molhado(0.8, 0.2), 0.6, 0.15 + 0.1 * i) for i in range(3)]), 0.16, 0.4, -7.0),
    "maldita_fera_mandibula": (lambda: (0.9, (urro(0.26, (130, 210, 160)), 0.8), (chiado(0.03, 1400, 9000) * cai(0.03, 110), 1.4, 0.23), (baque(1.0, 0.35), 1.1, 0.23), (pedacos(0.3, 18, 1800, 7000), 0.6, 0.24), (rosna(0.45, 110, 60), 0.8, 0.3)), 0.18, 0.5, -6.0),
    "maldita_fera_garras": (lambda: (0.7, (unha(0.65, 0.34), 1.2, 0.12), (unha(0.8, 0.3), 1.0, 0.14), (baque(0.9, 0.35), 0.9, 0.19), (rosna(0.4, 85, 65), 0.5)), 0.16, 0.45, -6.8),
    "maldita_fera_esmaga": (lambda: (1.4, (urro(0.35, (90, 170, 190)), 0.7), (cai_no_chao(0.7, 1.1), 1.4, 0.27), (baque(0.6, 0.6), 1.1, 0.27), (fogareu(0.6), 0.5, 0.3)), 0.22, 0.7, -4.0),
    "maldita_fera_chifrada": (lambda: (0.8, (rosna(0.25, 70, 130), 0.8), (zas(0.6, 0.26), 0.9, 0.1), (baque(0.85, 0.4), 1.2, 0.17), (metal(0.18, 520, 26, (1, 1.7)), 0.5, 0.17)), 0.17, 0.45, -6.5),
    "maldita_fera_rasante": (lambda: (0.6, (unha(0.7, 0.36), 1.2, 0.06), (rosna(0.35, 120, 80), 0.6)), 0.15, 0.4, -8.0),
    "maldita_fera_queda": (lambda: (1.3, (urro(0.35, (190, 150, 100)), 0.6), (cai_no_chao(0.75, 1.0), 1.3, 0.32), (fogareu(0.6), 0.6, 0.33)), 0.22, 0.7, -4.5),
})


def motor(dura, giros, aspero=0.55):
    """Dois cilindros grandes: estouros graves e desiguais, no ritmo pedido em `giros` por segundo."""
    t = tempo(dura)
    ritmo = np.interp(t, np.linspace(0, dura, len(giros)), giros)
    fase = np.cumsum(ritmo) / TAXA
    y = np.zeros(len(t))
    # O segundo cilindro estoura logo depois do primeiro, e nao no meio: e isso que da o galope.
    for atraso, forca in ((0.0, 1.0), (0.38, 0.8)):
        p = (fase + atraso) % 1.0
        y += forca * np.exp(-p * 5.5) * np.sin(TAU * p * 2.2)
    sopro = chiado(dura, 90, 1500) * (np.exp(-(fase % 1.0) * 7) + 0.7 * np.exp(-((fase + 0.38) % 1.0) * 7))
    return faixa(np.tanh(3.0 * y) + aspero * sopro, 45, 3200)


def pneu(dura, k=1.0):
    """Borracha gritando no chao."""
    t = tempo(dura)
    f = 980 * k * (1 + 0.05 * np.sin(TAU * 6 * t)) * np.interp(t, (0, dura), (1.08, 0.86))
    a = 2 * ((np.cumsum(f) / TAXA) % 1) - 1
    b = 2 * ((np.cumsum(f * 1.34) / TAXA) % 1) - 1
    return faixa(0.6 * a + 0.4 * b + 0.8 * chiado(dura, 900, 4200), 700, 4800) * onda(dura, 0.25)


# Motoqueira (016): motor, pneu e corrente.
COMBOS.update({
    "arrancada": (lambda: (1.35, (motor(1.25, (9, 13, 26, 36, 42, 46)) * onda(1.25, 0.3), 1.2), (pneu(0.35, 0.9), 0.35, 0.06), (fogareu(0.7), 0.5, 0.2)), 0.18, 0.5, -7.0),
    "cavalo_de_pau": (lambda: (0.95, (pneu(0.6), 0.9), (motor(0.7, (38, 30, 20)) * onda(0.7, 0.2), 0.8), (fogareu(0.6), 0.8, 0.12), (baque(0.9, 0.35), 0.8, 0.13)), 0.18, 0.45, -7.0),
    "laco_gira": (lambda: (0.5, (zas(0.8, 0.2), 0.8), (zas(1.0, 0.18), 0.9, 0.12), (elos(0.4, 9), 0.5)), 0.14, 0.4, -11.0),
    "laco": (lambda: (0.8, (elos(0.45, 12), 0.9), (zas(1.2, 0.16), 0.9), (metal(0.35, 760, 14, (1, 1.5, 2.6)), 0.7, 0.05), (fogareu(0.4), 0.5, 0.04)), 0.18, 0.5, -8.0),
    "empinada": (lambda: (0.95, (motor(0.9, (14, 30, 42, 46)) * onda(0.9, 0.4), 1.2), (pneu(0.25, 1.1), 0.3, 0.03)), 0.16, 0.45, -8.0),
    "roda_cai": (lambda: (1.0, (cai_no_chao(0.85, 0.9), 1.3), (metal(0.4, 210, 12, (1, 1.7, 2.9)), 0.6), (pneu(0.2, 0.8), 0.3, 0.02), (fogareu(0.5), 0.5, 0.03)), 0.2, 0.6, -5.0),
    "roda_segura": (lambda: (0.35, (metal(0.25, 1150, 22, (1, 1.45, 2.4)), 0.8), (tapa(1.4), 0.8)), 0.12, 0.35, -9.0),
    "globo_cai": (lambda: (1.5, (cai_no_chao(0.7, 1.1), 1.2), (metal(1.2, 146, 3.2, (1, 1.52, 2.31, 3.4, 4.9)), 1.2), (metal(0.6, 620, 9, (1, 1.7, 2.6)), 0.5, 0.03), (elos(0.5, 10), 0.4, 0.08)), 0.3, 0.9, -4.2),
    "globo_roda": (lambda: (1.5, (motor(1.45, (30, 46, 40, 52, 44, 56, 48, 60)) * onda(1.45, 0.3), 1.2), *[(metal(0.12, 380 + 40 * i, 30, (1, 1.6)), 0.4, 0.08 + 0.266 * i) for i in range(5)], (fogareu(1.2), 0.4)), 0.3, 0.9, -7.0),
    "motoqueira_roda": (lambda: (0.7, (elos(0.5, 12), 0.5), *[(junta(0.25, (zas(0.8 + 0.12 * i, 0.16), 0.9), (metal(0.12, 900 + 120 * i, 40, (1, 1.5)), 0.5, 0.05), (tapa(0.95), 0.7, 0.05)), 1.0, 0.1 + 0.1 * i) for i in range(3)]), 0.15, 0.4, -8.5),
    "motoqueira_pneu": (lambda: (0.8, (motor(0.65, (20, 40, 48, 44)) * onda(0.65, 0.5), 0.9), (pneu(0.4, 1.15), 0.5, 0.18), *[(tapa(1.0 + 0.1 * i), 0.7, 0.18 + 0.083 * i) for i in range(4)]), 0.14, 0.4, -8.0),
    "motoqueira_guidao": (lambda: (0.85, (zas(0.65, 0.24), 0.9), (metal(0.6, 430, 9, (1, 1.48, 2.6, 4.1)), 0.9, 0.18), (baque(1.05, 0.35), 1.1, 0.18)), 0.17, 0.45, -7.0),
    "motoqueira_correntada": (lambda: (1.2, (elos(0.3, 9), 0.6), (zas(0.7, 0.22), 0.8, 0.08), (cai_no_chao(0.85, 0.9), 1.3, 0.25), (metal(0.4, 560, 13, (1, 1.6, 2.7)), 0.7, 0.25), (fogareu(0.8), 1.0, 0.26)), 0.2, 0.6, -5.2),
    "motoqueira_escapamento": (lambda: (0.9, (motor(0.18, (18, 40)), 0.6), (tiro_seco(0.35, 52), 1.3, 0.17), (fogareu(0.6), 0.9, 0.17), (metal(0.25, 340, 18, (1, 1.9)), 0.4, 0.17)), 0.2, 0.5, -5.5),
    "motoqueira_helice": (lambda: (0.6, *[(zas(0.9 + 0.1 * i, 0.12), 0.8, 0.05 + 0.08 * i) for i in range(4)], (elos(0.4, 10), 0.6), (tapa(1.1), 0.8, 0.14), (tapa(1.25), 0.9, 0.24)), 0.14, 0.35, -9.0),
    "motoqueira_do_ceu": (lambda: (1.3, (motor(0.35, (44, 36, 26)) * onda(0.35, 0.4), 0.8), (cai_no_chao(0.75, 1.0), 1.4, 0.32), (metal(0.5, 190, 10, (1, 1.7, 2.9)), 0.7, 0.32), (fogareu(0.6), 0.7, 0.33)), 0.2, 0.6, -4.8),
})


def gutural_(dura, notas, pulsos=0.0):
    """Voz de metal: garganta grave e aberta, com a boca de um homem, o ar rasgado por cima e um ronco uma oitava abaixo."""
    y = junta(dura, (garganta(dura, notas, ((520, 1.0), (1080, 0.75), (2450, 0.4)), 0.72, 38) * onda(dura, 0.12), 1.0),
              (garganta(dura, [n * 0.5 for n in notas], ((160, 1.0), (420, 0.8)), 0.75, 27) * onda(dura, 0.15), 0.9), (chiado(dura, 1500, 6500) * onda(dura, 0.12), 0.24))
    y = np.tanh(2.2 * y)
    return y * (0.55 + 0.45 * np.abs(np.sin(np.pi * pulsos * tempo(len(y) / TAXA)[:len(y)]))) if pulsos else y


def microfonia(dura, de, ate):
    """Apito de caixa de som: um tom so que cresce ate doer e escorrega um pouco."""
    t = tempo(dura)
    f = np.interp(t, (0, dura * 0.6, dura), (de, ate, ate * 0.97)) * (1 + 0.004 * np.sin(TAU * 7 * t))
    a = TAU * np.cumsum(f) / TAXA
    return (np.sin(a) + 0.35 * np.sin(2 * a) + 0.12 * np.sin(3 * a)) * np.clip(t / dura / 0.55, 0, 1) ** 2 * onda(dura, 0.75)


def gente_correndo(dura):
    """Muito pe no chao, cada vez mais perto, com o grito da turma."""
    t = tempo(dura)
    y = np.zeros(len(t))
    for i in range(int(dura * 34)):
        quando = sorte.uniform(0, max(0.01, dura - 0.13))
        p = baque(sorte.uniform(1.1, 1.8), 0.12)
        k = int(quando * TAXA)
        n = min(len(p), len(y) - k)
        y[k:k + n] += p[:n] * sorte.uniform(0.3, 0.8) * (0.35 + 0.65 * quando / dura)
    return y


def berro_da_turma(dura):
    """Umas vinte gargantas juntas, todas em notas diferentes."""
    return junta(dura, *[(garganta(dura, [sorte.uniform(120, 260) * k for k in (0.9, 1.1, 1.0)], ((620, 1.0), (1250, 0.7)), 0.35, sorte.uniform(20, 34)) * onda(dura, sorte.uniform(0.2, 0.6)), 0.24) for _ in range(20)])


# Vocalista (018): voz, ferro, microfonia e plateia.
COMBOS.update({
    "gutural": (lambda: (1.05, (assopro(0.26, 500, 2600), 0.35), (gutural_(0.62, (92, 78, 84, 70), 5.0), 1.3, 0.26), (baque(0.9, 0.3), 0.7, 0.27)), 0.22, 0.6, -5.5),
    "pedestal": (lambda: (0.6, (zas(0.7, 0.24), 1.0, 0.12), (metal(0.35, 540, 13, (1, 1.52, 2.7)), 0.4, 0.2), (gutural_(0.2, (110, 80)), 0.5, 0.18)), 0.14, 0.4, -8.0),
    "pedestal_finca": (lambda: (0.9, (baque(1.0, 0.35), 1.1), (metal(0.75, 330, 6, (1, 1.49, 2.63, 4.2)), 1.0), (pedacos(0.4, 14, 500, 2400, 40), 0.3, 0.02)), 0.2, 0.55, -6.5),
    "pedestal_volta": (lambda: (0.7, *[(zas(0.8 + 0.07 * i, 0.13), 0.7, 0.09 * i) for i in range(6)], (microfonia(0.6, 700, 1500), 0.16)), 0.14, 0.4, -9.5),
    "pedestal_mao": (lambda: (0.35, (tapa(1.2), 0.9), (metal(0.28, 700, 17, (1, 1.5, 2.6)), 0.6)), 0.12, 0.35, -9.0),
    "sangria": (lambda: (1.2, (baque(1.3, 0.2), 0.8), (baque(1.1, 0.25), 0.9, 0.1), (gutural_(0.55, (70, 120, 96)), 1.1, 0.19), (molhado(0.8, 0.45), 0.8, 0.2), (cai_no_chao(0.9, 0.8), 1.0, 0.2)), 0.22, 0.6, -5.0),
    "muro_abre": (lambda: (1.5, (microfonia(1.1, 420, 1180), 0.5), (gutural_(0.75, (64, 72, 60)), 1.0, 0.33), (metal(0.6, 210, 6, (1, 1.5, 2.4)), 0.5, 0.32)), 0.3, 0.9, -5.5),
    "muro_corre": (lambda: (0.62, (gente_correndo(0.5), 1.1), (berro_da_turma(0.5), 1.0)), 0.2, 0.5, -5.5),
    "muro_bate": (lambda: (1.6, (cai_no_chao(0.65, 1.2), 1.6), (tapa(0.7), 0.8), (tapa(0.9), 0.6, 0.03), (berro_da_turma(1.1), 0.7, 0.03), (gente_correndo(0.4), 0.6, 0.05), (metal(0.6, 180, 7, (1, 1.6, 2.7)), 0.4)), 0.3, 0.9, -3.8),
    "microfonia": (lambda: (1.1, (microfonia(0.35, 900, 2100), 0.22), (gutural_(0.7, (88, 104, 74)), 1.2, 0.3)), 0.28, 0.8, -6.0),
    "vocalista_bate_cabeca": (lambda: (0.85, *[(junta(0.3, (baque(1.0 + 0.08 * i, 0.26), 1.0), (tapa(0.8 + 0.1 * i), 0.7), (gutural_(0.12, (100 - 8 * i, 74)), 0.4)), 0.8 + 0.2 * i, 0.15 + 0.117 * i) for i in range(3)], (zas(0.7, 0.16), 0.6)), 0.15, 0.4, -7.0),
    "vocalista_refrao": (lambda: (1.0, (assopro(0.19, 500, 2400), 0.3), (gutural_(0.52, (104, 130, 116, 98), 5.0), 1.2, 0.2), (microfonia(0.4, 800, 1300), 0.1, 0.3)), 0.22, 0.6, -6.5),
    "vocalista_cabo": (lambda: (0.75, *[(junta(0.26, (zas(0.75 + 0.12 * i, 0.17), 1.0), (tapa(1.15), 0.7, 0.05), (metal(0.12, 820 + 90 * i, 36, (1, 1.5)), 0.4, 0.05)), 1.0, 0.1 + 0.117 * i) for i in range(3)]), 0.15, 0.4, -8.0),
    "vocalista_breakdown": (lambda: (1.35, (zas(0.55, 0.26), 0.9, 0.06), (cai_no_chao(0.65, 1.1), 1.5, 0.27), (metal(0.9, 165, 5, (1, 1.5, 2.6, 4.1)), 0.9, 0.27), (gutural_(0.4, (62, 50)), 0.7, 0.27)), 0.24, 0.7, -4.5),
    "vocalista_gancho": (lambda: (0.85, (zas(0.9, 0.2), 1.0, 0.05), (metal(0.6, 480, 9, (1, 1.47, 2.6)), 0.9, 0.185), (baque(1.1, 0.3), 0.9, 0.185), (gutural_(0.2, (84, 128)), 0.5, 0.16)), 0.17, 0.45, -7.0),
    "vocalista_cabo_solto": (lambda: (0.6, *[(junta(0.24, (zas(1.1 + 0.1 * i, 0.12), 0.9), (tapa(1.1 + 0.15 * i), 0.9, 0.05), (metal(0.1, 950, 40, (1, 1.6)), 0.4, 0.05)), 1.0, 0.1 + 0.117 * i) for i in range(2)]), 0.14, 0.35, -8.5),
    "vocalista_palco": (lambda: (1.35, (gutural_(0.34, (96, 130)), 0.7), (cai_no_chao(0.72, 1.0), 1.4, 0.33), (tapa(0.75), 0.7, 0.33), (berro_da_turma(0.6), 0.4, 0.36)), 0.22, 0.65, -5.0),
})


def do_combo(partes, quanto, dura):
    return lambda _: sala(junta(*partes()), quanto, dura)


SONS.update({nome: (do_combo(*receita[:3]), 1, receita[3]) for nome, receita in COMBOS.items()})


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
