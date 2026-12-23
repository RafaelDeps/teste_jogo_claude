"""Compoe as opcoes de trilha do zero. Cada uma tem duas camadas do mesmo tamanho: calma e aperto.
Uso: blender -b --factory-startup -P ferramentas/gerar_musica.py -- arte/sons/musica"""
import sys
import wave

import numpy as np

TAXA = 32000
sorte = np.random.default_rng(7)


def hz(nota):
    return 440.0 * 2 ** ((nota - 69) / 12)


def tempo(dura):
    return np.arange(int(dura * TAXA)) / TAXA


def filtro(x, corte, alto=False):
    """Passa-baixa (ou alta) suave, feito no espectro."""
    f = np.fft.rfftfreq(len(x), 1 / TAXA)
    g = 1 / np.sqrt(1 + (f / corte) ** 4)
    return np.fft.irfft(np.fft.rfft(x) * (1 - g if alto else g), len(x))


def corda(nota, dura, brilho=0.5, abafa=0.996):
    """Corda dedilhada (Karplus-Strong), um periodo por vez."""
    n = int(TAXA / hz(nota))
    onda = filtro(sorte.uniform(-1, 1, max(n, 8)), 800 + 9000 * brilho)
    partes = []
    for _ in range(int(dura * TAXA / n) + 1):
        partes.append(onda)
        onda = abafa * (0.5 * onda + 0.5 * np.roll(onda, 1))
    y = np.concatenate(partes)[: int(dura * TAXA)]
    return y / (np.abs(y).max() + 1e-9) * np.minimum(1, (dura - tempo(dura)[: len(y)]) * 60)


def baixo(nota, dura, sujo=1.5):
    t = tempo(dura)
    serra = 2 * ((hz(nota) * t) % 1) - 1
    y = filtro(serra, 500 + 300 * sujo) * 0.7 + np.sin(2 * np.pi * hz(nota) * t) * 0.6 + corda(nota + 12, dura, 0.7, 0.98) * 0.25
    return np.tanh(y * sujo) * np.minimum(1, t * 250) * np.exp(-t * 2.2) * np.minimum(1, (dura - t) * 80)


def guitarra(nota, dura, ganho=7.0, abafada=False):
    """Quinta com distorcao e um filtro no lugar da caixa."""
    a = 0.97 if abafada else 0.998
    y = sum(corda(nota + i, dura, 0.6, a) for i in (0, 7, 12))
    return filtro(filtro(np.tanh(y * ganho), 3800), 110, True) * 0.6


def funk(notas, dura):
    return filtro(sum(corda(n, dura, 0.95, 0.95) for n in notas), 700, True) * 0.5


def solo(nota, dura):
    t = tempo(dura)
    fase = 2 * np.pi * np.cumsum(hz(nota) * (1 + 0.006 * np.sin(2 * np.pi * 5.5 * t) * np.minimum(1, t * 4))) / TAXA
    y = np.sign(np.sin(fase)) * 0.5 + np.sin(fase * 2.003) * 0.3
    return filtro(y, 3000) * np.minimum(1, t * 120) * np.exp(-t * 1.5) * np.minimum(1, (dura - t) * 60)


def bumbo():
    t = tempo(0.32)
    return np.tanh(np.sin(2 * np.pi * (48 * t + 9 * (1 - np.exp(-t * 32)))) * 2.2) * np.exp(-t * 11)


def caixa():
    t = tempo(0.24)
    return (filtro(sorte.normal(0, 0.6, len(t)), 1500, True) * np.exp(-t * 19) + np.sin(2 * np.pi * 190 * t) * np.exp(-t * 26)) * 0.9


def palma():
    t = tempo(0.22)
    e = sum(np.exp(-np.maximum(0, t - d) * 60) * (t >= d) for d in (0, 0.011, 0.023)) + np.exp(-t * 18) * 0.5
    return filtro(sorte.normal(0, 0.5, len(t)), 1100, True) * e * 0.5


def prato(dura=0.05):
    t = tempo(dura * 4)
    return filtro(sorte.normal(0, 0.5, len(t)), 6500, True) * np.exp(-t / dura)


class Faixa:
    """`compassos` de 4 tempos. O que passa do fim volta para o comeco, para emendar sem corte."""

    def __init__(self, bpm, compassos=8, suingue=0.0):
        self.passo = 60 / bpm / 4
        self.suingue = suingue
        self.x = np.zeros(int(round(compassos * 16 * self.passo * TAXA)))

    def por(self, onde, som, volume):
        """`onde` em semicolcheias desde o inicio."""
        i = int((onde + (self.suingue if onde % 2 else 0)) * self.passo * TAXA)
        np.add.at(self.x, (i + np.arange(len(som))) % len(self.x), som * volume)


def veludo():
    """Disco-rock de salto alto: 122, mi menor."""
    calma, aperto = Faixa(122), Faixa(122)
    s = calma.passo
    raizes = [28, 28, 31, 33, 28, 28, 24, 26]
    linha = [0, None, 12, 0, None, 12, 10, None, 0, None, 12, 0, 7, None, 10, 12]
    melodia = [(0, 76, 3), (3, 79, 3), (6, 81, 2), (10, 79, 2), (12, 76, 4)]
    for c in range(8):
        b, r = c * 16, raizes[c]
        for i in range(4):
            calma.por(b + i * 4, bumbo(), 0.8)
            calma.por(b + i * 4 + 2, prato(0.09), 0.3)
            calma.por(b + i * 4, prato(0.02), 0.2)
        for i in (4, 12):
            calma.por(b + i, caixa(), 0.5)
            calma.por(b + i, palma(), 0.6)
        for i, d in enumerate(linha):
            if d is not None:
                calma.por(b + i, baixo(r + d, s * 1.1), 0.5)
        for i in (2, 3, 6, 10, 11, 14):
            calma.por(b + i, funk([r + 36, r + 39 if r != 24 else r + 40, r + 43], s * 0.8), 0.32)
        for i, d in ((0, 3), (3, 3), (6, 4), (12, 2), (14, 2)):
            aperto.por(b + i, guitarra(r + 12, s * d), 0.5)
        for i in range(16):
            aperto.por(b + i, prato(0.018), 0.22 if i % 2 else 0.12)
        if c % 2 == 1:
            for i, n, d in melodia:
                aperto.por(b - 16 + i, solo(n, s * d), 0.3)
                aperto.por(b + i, solo(n - 2, s * d), 0.3)
    return calma, aperto


def soda():
    """Punk de garagem: 172, la maior, sem respirar."""
    calma, aperto = Faixa(172, 16), Faixa(172, 16)
    s = calma.passo
    raizes = [33, 33, 36, 38] * 3 + [29, 31, 33, 33]
    for c in range(16):
        b, r = c * 16, raizes[c]
        for i in (0, 6, 8):
            calma.por(b + i, bumbo(), 0.8)
        for i in (4, 12):
            calma.por(b + i, caixa(), 0.85)
        for i in range(0, 16, 2):
            calma.por(b + i, prato(0.035), 0.28)
            calma.por(b + i, baixo(r, s * 1.9, 2.4), 0.45)
            calma.por(b + i, guitarra(r + 12, s * 1.7, 4, True), 0.3)
        aperto.por(b, guitarra(r + 12, s * 7, 10), 0.55)
        aperto.por(b + 8, guitarra(r + 12, s * 5, 10), 0.55)
        aperto.por(b + 14, guitarra(r + 14, s * 2, 10), 0.5)
        if c % 4 == 0:
            aperto.por(b, prato(0.5), 0.5)
        if c % 4 == 3:
            for i in range(8, 16):
                aperto.por(b + i, caixa(), 0.3 + 0.05 * (i - 8))
        for i, n in ((0, 81), (4, 79), (6, 81), (8, 84), (12, 81)) if c % 2 == 0 else ((0, 79), (4, 76), (8, 74), (12, 76)):
            aperto.por(b + i, solo(n, s * 3), 0.26)
    return calma, aperto


def beco():
    """Pisada malandra: 100, re menor de blues, com suingue."""
    calma, aperto = Faixa(100, 8, 0.28), Faixa(100, 8, 0.28)
    s = calma.passo
    riff = [(0, 0, 2), (3, 0, 1), (4, 3, 2), (6, 5, 2), (8, 6, 1), (9, 5, 1), (10, 3, 2), (13, 0, 1), (14, -2, 2)]
    fim = [(0, 0, 2), (3, 0, 1), (4, 3, 2), (6, 5, 2), (8, 10, 2), (10, 7, 2), (12, 5, 2), (14, 3, 2)]
    for c in range(8):
        b = c * 16
        for i in (0, 7, 8):
            calma.por(b + i, bumbo(), 0.95)
        for i in (4, 12):
            calma.por(b + i, palma(), 0.95)
            calma.por(b + i, caixa(), 0.6)
        for i in range(0, 16, 2):
            calma.por(b + i, prato(0.03), 0.18)
        for i, d, dura in fim if c % 4 == 3 else riff:
            calma.por(b + i, baixo(26 + d, s * dura, 3.0), 0.55)
            aperto.por(b + i, guitarra(38 + d, s * dura, 9), 0.55)
        for i in range(16):
            aperto.por(b + i, prato(0.02), 0.25 if i % 4 == 2 else 0.12)
        for i in (0, 8):
            calma.por(b + i + 6, funk([62, 65, 69], s), 0.4)
        if c % 2 == 1:
            for i, n, d in ((0, 74, 3), (3, 77, 1), (4, 79, 2), (6, 80, 2), (8, 79, 2), (10, 77, 2), (12, 74, 4)):
                aperto.por(b + i, solo(n, s * d), 0.3)
    return calma, aperto


def salvar(caminho, x):
    with wave.open(caminho, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(TAXA)
        w.writeframes((np.clip(x, -1, 1) * 32767).astype("<i2").tobytes())


pasta = sys.argv[sys.argv.index("--") + 1]
for nome, compor in (("veludo", veludo), ("soda", soda), ("beco", beco)):
    calma, aperto = (np.tanh(f.x * 0.9) for f in compor())
    # As duas juntas nunca passam do teto.
    teto = 0.92 / np.abs(calma + aperto).max()
    teto = min(teto, 0.92 / np.abs(calma).max())
    for camada, x in (("calma", calma * teto), ("aperto", aperto * teto)):
        salvar(f"{pasta}/{nome}_{camada}.wav", x)
        emenda = abs(x[0] - x[-1]) / (np.abs(np.diff(x)).max() + 1e-9)
        print(f"{nome} {camada}: {len(x) / TAXA:.2f} s, pico {np.abs(x).max():.2f}, media {np.sqrt((x ** 2).mean()):.3f}, emenda {emenda:.2f}")
