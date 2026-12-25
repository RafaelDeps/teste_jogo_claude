"""Gente da plateia para o muro da morte (018). Uso: blender -b --factory-startup -P arte/modelos/efeitos/plateia.py -- arte/modelos/efeitos
Quatro vultos de 1,7 m olhando para -Z, com a origem nos pes: correndo de punho no alto, com o chifre no alto, de ombro e batendo cabeca."""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "lutadores"))
import corpo  # noqa: E402
from corpo import Parte, comecar, salvar  # noqa: E402

# `_grade` guarda o valor antigo como padrao: muda junto.
corpo.VOLTA, corpo.FATIAS = 10, 6
corpo._grade.__defaults__ = (corpo.VOLTA,)
comecar()
COR = "#8a1020"


def membro(p, a, b, c, ra, rb, rc):
    p.tubo(a, b, ra, rb, COR, meias=2)
    p.tubo(b, c, rb, rc, COR, meias=2)


def gente(nome, inclina, cabeca, mao_d, mao_e, passo, cabelo, dedos=False):
    """`inclina` e quanto o peito vai para a frente; `passo` abre as pernas."""
    p = Parte(nome)
    q = (0, 0.86, 0.05)
    o = (0, 1.32, 0.05 - inclina)
    p.tubo(q, o, 0.17, 0.215, COR, meias=3)
    # Aba da camisa aberta: quebra o contorno de boneco.
    for x in (-0.15, 0.15):
        p.ponta((x, 0.95, 0.1), (x * 1.5, 0.62, 0.3), 0.1, COR)
    for lado, vai in ((-1, passo), (1, -passo)):
        pe = (0.14 * lado, 0.07, -vai)
        joelho = (0.15 * lado, 0.46, -vai * 0.35 - 0.13)
        membro(p, (0.1 * lado, 0.86, 0.05), joelho, pe, 0.115, 0.085, 0.07)
        p.bloco((pe[0], 0.06, pe[2] - 0.06), (0.13, 0.12, 0.3), COR, 0.5)
    for lado, mao in ((1, mao_d), (-1, mao_e)):
        ombro = (0.23 * lado, 1.38, o[2])
        meio = tuple((ombro[k] + mao[k]) / 2 + (0.07 * lado, -0.06, 0.05)[k] for k in range(3))
        membro(p, ombro, meio, mao, 0.085, 0.065, 0.055)
        p.bola(mao, 0.075, COR)
        if dedos and lado == 1:
            for dx in (-0.05, 0.05):
                p.tubo((mao[0] + dx, mao[1] + 0.04, mao[2]), (mao[0] + dx * 1.5, mao[1] + 0.19, mao[2] - 0.01), 0.022, 0.016, COR, meias=1)
    p.tubo((0, 1.42, o[2]), (cabeca[0], cabeca[1] - 0.08, cabeca[2]), 0.075, 0.065, COR, meias=2)
    p.bloco(cabeca, (0.21, 0.27, 0.24), COR, 0.75)
    for a, b, r in cabelo:
        p.ponta(tuple(cabeca[k] + a[k] for k in range(3)), tuple(cabeca[k] + b[k] for k in range(3)), r, COR)


MOICANO = [((0, 0.08 + 0.02 * i, 0.09 - 0.06 * i), (0, 0.3 - 0.02 * abs(i - 1), 0.16 - 0.07 * i), 0.055) for i in range(4)]
LONGO = [((0.08 * s, 0.06, 0.06), (0.17 * s, -0.3 - 0.06 * abs(s), 0.22), 0.075) for s in (-1, 0, 1)]
CAIDO = [((0.07 * s, 0.05, -0.06), (0.12 * s, -0.42, -0.24 + 0.05 * abs(s)), 0.08) for s in (-1, 0, 1)]
ESPETADO = [((0.06 * x, 0.08, 0.05 * z), (0.17 * x, 0.25, 0.14 * z), 0.05) for x, z in ((-1, -1), (1, -1), (-1, 1), (1, 1), (0, 0))]

gente("fa_corre", 0.2, (0, 1.6, -0.24), (0.3, 1.92, -0.2), (-0.36, 1.1, 0.22), 0.34, MOICANO)
gente("fa_chifre", 0.05, (0.02, 1.64, -0.06), (0.26, 2.02, -0.12), (-0.4, 1.0, -0.2), 0.22, LONGO, True)
gente("fa_ombro", 0.36, (-0.05, 1.46, -0.46), (0.2, 1.1, -0.42), (-0.34, 1.05, -0.3), 0.4, ESPETADO)
gente("fa_cabelo", 0.3, (0, 1.42, -0.42), (0.34, 1.7, -0.3), (-0.36, 0.85, 0.12), 0.26, CAIDO)

salvar("plateia")
