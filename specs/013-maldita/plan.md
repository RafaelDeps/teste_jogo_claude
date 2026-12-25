# Implementation Plan: Maldita

**Branch**: `001-duelo-arena` | **Date**: 2026-12-24 | **Spec**: [spec.md](spec.md)

## Summary

The beast is a second `DadosLutador` (`dados/lutadores/maldita_fera.tres`), pointed to by the new field `DadosLutador.outra` of
the woman. Changing form is `l.dados = l.dados.outra`: every rule already reads `l.dados`, so attacks, combos, speed, damage
and powers follow. On the screen, `LutadorVisao` holds two bodies and shows one.

## Technical Context

Godot 4.8, GDScript, Blender 5.2 by script, GdUnit4. Deterministic at 60 steps per second. 32,000 triangles per body.

## Constitution Check

| Principle | How |
|---|---|
| I Feel | change takes 24 steps, cancels nothing of who hits first; the answer to a button does not change |
| II Tests first | `testes/regras/test_maldita.gd`, `testes/bot/test_bot_maldita.gd`, `testes/visao/test_maldita_visao.gd` before the code |
| III Smooth | both bodies warmed up in the loading of the fight (`preparo.gd`) |
| IV Style | hero proportions, no round shapes, mouth closed, lopsided smile |
| V Small | one new field instead of ifs all over; she reuses the pieces of the other kits |
| VII Assets | mannequin CC0 already used by the others; everything else made here |
| VIII Learning | `aprendizado/lutador-novo.md`, `modelar-lutadores.md`, `sons.md`, `animacao-e-efeitos.md` |

No violations.

## Research

- **Two data sheets or one with ifs?** Two. Everything (tree of combos, speed, icons, bots) already comes from `l.dados`.
  Careful: things kept by index (`recargas`, `guardados`) need a pair, one for each form.
- **Automatic or chosen change?** Chosen. Other games turn the character by force when the bar fills; here the player decides,
  and the price is not being able to defend.
- **Same skeleton for both**: poses are angles, so the beast uses the same rig, 1.18 times bigger, with its own poses.

## Data

| Field | Where | Meaning |
|---|---|---|
| `outra: DadosLutador` | `DadosLutador` | the other form; empty for everybody else |
| `furia: float` | `Lutador` | 0 to 100; +0.055 per point of damage given, +0.04 per point received (first values) |
| `fera: bool` | `Lutador` | which form |
| `recargas_outra` | `Lutador` | recharges of the form that is not in use; they also run |

Constants in `jogo/regras/poderes/maldita.gd` (`KitMaldita`): `MINIMO` 34, `DURA` 720 steps for 100, `POR_ACERTO` 4,
`ABERTA` 22 steps, `COURO` .86, `SE_SOLTA` .5.

Final values: woman speed 1.04, damage 1.0; beast speed 1.13, damage 1.18 (the Sombra keeps the highest); both life 1.05,
dash .95. The hide of the beast lets 86% of the damage through (`COURO`), and a parried beast is open for half the time
(`SE_SOLTA`): without them she was weaker than the woman, since she has neither defense nor parry.

| Attack | prep / active / recovery | Damage | Notes |
|---|---|---|---|
| `rasgo` | 14 / - / 16 | 115 | shot, 17 m/s, breaks on solid things |
| `coice` | 10 / 5 / 18 | 95 | pushes 11 m/s, slides her back 3.5 m |
| `surto` | 16 / 6 / 10 | 90 | radius 2.6; changes on the first active step |
| `bote` | 12 / 24 / 18 | 135 | up to 8 m, `derruba` |
| `uivo` | 18 / 6 / 18 | 80 | ring of 5 m, slows for 110 steps |
| `voltar` | 8 / 1 / 6 | 0 | |
| `fome` | special, mark 48 steps | 430 | radius 2.7, on the ground under the enemy |

### Combos (final values are measured with the tool of 011)

| Woman | Command | | Beast | Command |
|---|---|---|---|---|
| UNHADAS | L L L L | | DESPEDAÇA | L L L |
| CHICOTADA (chain of the collar) | L L ... L | | MANDÍBULA | L ... P |
| CASACO NA CARA | L P L | | GARRA DUPLA | P L L |
| CABEÇADA | L ... P L | | ESMAGA | P ... P |
| BOTA NO QUEIXO | P L (up) | | CHIFRADA | P P (up) |
| ar: ARRANHÃO | ar: L L L | | ar: RASANTE | ar: L L L |
| ar: PISADA DE BOTA | ar: L P (down) | | ar: QUEDA DA FERA | ar: P L (down) |

## Files

Rules: `jogo/regras/poderes/maldita.gd`, `dados_lutador.gd`, `lutador.gd`, `poder.gd`, `especial.gd`, `efeitos.gd`, `combate.gd`,
`partida.gd`, `dados/lutadores/maldita{,_fera}.tres`, `dados/golpes/{rasgo,coice,surto,bote,uivo,voltar,fome}.tres`,
`dados/golpes/combos/maldita{,_fera}/*.tres`. Bot: `jogo/bot/bot_poderes.gd`. Screen: `lutador_visao.gd`,
`jogo/visao/efeitos/maldita/`, `poses/maldita.gd`, `cenas.gd`, `icones.gd`, `painel.gd`, `lista_combos.gd`, `som_luta.gd`,
`corpo_ossos.gd`, `escolha.gd`, `preparo.gd`. Art: `arte/modelos/lutadores/maldita/`, `ferramentas/gerar_sons.py`.
