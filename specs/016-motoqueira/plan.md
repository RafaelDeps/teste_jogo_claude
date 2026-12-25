# Implementation Plan: Motoqueira

**Branch**: `001-duelo-arena` | **Date**: 2026-12-25 | **Spec**: [spec.md](spec.md)

## Summary

One more kit (`KitMotoqueira`) in the shape of the others. Three things are new in the rules: a power whose direction the player
steers while it lasts, a hit whose throw goes to the side asked, and a special in which she moves on the inside of a globe.

## Technical Context

Godot 4.8, GDScript, Blender 5.2 by script, GdUnit4. Deterministic at 60 steps per second. 32,000 triangles, motorcycle included.

## Constitution Check

| Principle | How |
|---|---|
| I Feel | the ride answers to the movement in the same step; the second press brakes at once |
| II Tests first | `testes/regras/test_motoqueira.gd`, `testes/bot/test_bot_motoqueira.gd`, `testes/visao/test_motoqueira_visao.gd` before the code |
| III Smooth | one motorcycle built in the loading and only shown when used; no light of its own |
| IV Style | flow of 014 (`cara.py`), planes and blocks, mouth closed |
| V Small | reuses `KitCampea.onda`, `Efeitos.ferir_na_linha`, `Condicoes.do_golpe`; no new field in `Lutador` |
| VII Assets | mannequin CC0 already used by the others; motorcycle and everything else made here |
| VIII Learning | `aprendizado/lutador-novo.md`, `modelar-lutadores.md`, `sons.md`, `animacao-e-efeitos.md` |

No violations.

## Research

- **Mount as a state or as an attack?** Attack: a long active time, `ja_acertou` meaning "stopped". No new state, so defense,
  parry, being hit and the Sombra's steal keep working.
- **Steering**: up to 3.5 degrees per step towards the side asked; with nothing pressed she goes straight. Half turn: 0.86 s.
- **Held in the globe**: the enemies are kept stunned lap by lap (as in the wheel of the Capoeirista), not `AGARRADO`, which holds
  only one.
- **Special of the others**: ring that holds (Capoeirista), beast that crosses (Invocadora), press from above (Sucateiro), mouth
  from below (Maldita). A globe with her riding inside is not there yet, and it is from our circus.

## Data

Attacks (first values; final ones in `medidas.md`):

| Attack | prep / active / recovery | Damage | Notes |
|---|---|---|---|
| `arrancada` | 14 / 84 / 14 | 115 | 15.5 m/s, throws (10, 7), each enemy once, recharge 420 |
| `cavalo_de_pau` | 8 / 5 / 16 | 85 | radius 2.6, fire 3 x 9 |
| `laco` | 15 / 4 / 18 | 80 | line of 7 m, fire 3 x 9, throws at 15 m/s to the side asked, recharge 300 |
| `empinada` | 10 / 34 / 16 | 125 | walks 2.4 m, stops shots in a front of 140 degrees, falls in radius 1.9, recharge 330 |
| `globo` | special, mark 45 steps | 430 | radius 2.6; 5 laps of 16 steps |

Passive: +18% on who is on fire, and the fire goes back to at least 2 ticks.

### Combos

| Name | Command | |
|---|---|---|
| CORRENTE EM RODA | L L L | chain around her, 3 hits |
| PNEU NA CARA | L ... L L | tyre grinding, 4 hits |
| GUIDÃO | P P L | pulls the handlebar and headbutts |
| CORRENTADA DE FOGO | P L ... P | chain from above on the ground, fire; the strongest |
| ESCAPAMENTO | L P | shot of the pipe upwards (up) |
| ar: HÉLICE | ar: L L L | chain as a propeller |
| ar: MOTO DO CÉU | ar: P P | falls with the motorcycle (down) |

## Files

Rules: `jogo/regras/poderes/motoqueira.gd`, links in `poder.gd`, `especial.gd`, `efeitos.gd`, `efeito.gd`, `movimento.gd`,
`combate.gd`, `mapa.gd` (`ate_a_beira`, moved from the Maldita), `dados/lutadores/motoqueira.tres`,
`dados/golpes/{arrancada,cavalo_de_pau,laco,empinada,globo}.tres`, `dados/golpes/combos/motoqueira/*.tres`. Bot:
`jogo/bot/bot_poderes.gd`. Screen: `jogo/visao/efeitos/motoqueira/`, `poses/motoqueira.gd`, `cenas.gd`, `icones.gd`,
`som_luta.gd`, `corpo_ossos.gd`, `escolha.gd`. Art: `arte/modelos/lutadores/motoqueira/`, `ferramentas/gerar_sons.py`.

## Adjusted while building

- GUIDÃO is a swing with the handlebar as a bat, with both hands, instead of a headbutt: the piece already exists loose in the model.
- The motorcycle is one file with five loose pieces (chassis, handlebar, exhaust, two wheels), so the combos hold the real pieces.
- `LutadorVisao.apoiar` lays or turns the whole body together with the motorcycle, and undoes it before the next frame.
- During the globe the camera looks at the middle of the cage (`EfeitosPoder.foco`), otherwise it would go up and down at every lap.
- Weapons limit: 7,000 triangles for her alone; the body pays the difference.
