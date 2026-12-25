# Implementation Plan: Vocalista

**Branch**: `001-duelo-arena` | **Date**: 2026-12-25 | **Spec**: [spec.md](spec.md)

## Summary

One more kit (`KitVocalista`). New in the rules: one number per fighter, the owed life; a cone that the player turns while it
lasts; a weapon that stays in the arena and comes back; two moving walls.

## Technical Context

Godot 4.8, GDScript, Blender 5.2 by script, GdUnit4. Deterministic at 60 steps per second. 32,000 triangles, stand included.

## Constitution Check

| Principle | How |
|---|---|
| I Feel | the cost is paid when the power leaves, not when the button is pressed: interrupted, nothing is lost |
| II Tests first | `testes/regras/test_vocalista.gd`, `testes/bot/test_bot_vocalista.gd`, `testes/visao/test_vocalista_visao.gd` before the code |
| III Smooth | the crowd is one mesh repeated by the card (MultiMesh), built in the loading |
| IV Style | flow of 014, planes and blocks, mouth closed; blood is light and rings, never gore |
| V Small | one new field in `Lutador` (`fiado`); reuses `KitCampea.onda`, `KitSucateiro.arrastar`, `Efeitos.toca` |
| VII Assets | mannequin CC0 already used by the others; everything else made here |
| VIII Learning | `aprendizado/lutador-novo.md`, `modelar-lutadores.md`, `sons.md`, `animacao-e-efeitos.md` |

No violations.

## Research

- **Owed life**: spent life stays as `fiado`. A hit brings back 45% of its damage from it; it drains 30 per second. Bonus: up to
  +22%, full with 150 owed. The special does not get the bonus, to be equal to the stolen one, but heals.
- **Cost**: paid in the first step after the warning. Leaves at least 30 of life, so he is always in the fight and never defeats
  himself. Health taken by him is not a hit: no special bar, no combo, no event of damage.
- **Scream**: an attack with several hits in a cone (as in `escopeta`, tested by angle and distance), not a flying effect: it
  follows his direction, turned up to 1.6 degrees per step.
- **Stand**: an effect with three phases, flying, stuck, returning; the second press is the child power, as in the Entregadora.
- **Walls**: one effect; the front of each wall is a function of its age. Who is touched is hit once and carried with `arrasto`.

## Data

Attacks (first values; final ones in `medidas.md`):

| Attack | prep / active / recovery | Damage | Cost | Notes |
|---|---|---|---|---|
| `gutural` | 16 / 31 / 16 | 130 in 6 hits | 50 | cone of 6 m, 50 degrees; recharge 360 |
| `pedestal` | 13 / 4 / 14 | 100 | 35 | 22 m/s, up to 12 m, stuck for 240 steps |
| `volta_pedestal` | 8 / 4 / 10 | 65 | 0 | 24 m/s, pulls 3 m; recharge of the pair 300 |
| `sangria` | 12 / 4 / 16 | 55 | 120 | radius 2.6, pushes; recharge 480 |
| `muro` | special, line 45 steps, run 26 | 60 + 340 | 0 | 7 m long, walls from 8 m on each side |

### Combos

| Name | Command | |
|---|---|---|
| BATE-CABEÇA | L L L L | three headbangs with the hair as a whip |
| REFRÃO | L L ... L L | screams in the face, 4 hits |
| MICROFONE NO CABO | P L P | the microphone spins around him, 3 hits |
| BREAKDOWN | P ... P P | the stand smashes the ground; the strongest |
| GANCHO DE FERRO | P P | the clawed feet lift the enemy (up) |
| ar: CABO SOLTO | ar: P L L | the microphone comes down as a whip, twice |
| ar: PULO DO PALCO | ar: L L ... P | stage dive with the elbow (down) |

## Files

Rules: `jogo/regras/poderes/vocalista.gd`, links in `poder.gd`, `especial.gd`, `efeitos.gd`, `efeito.gd`, `movimento.gd`,
`combate.gd`, `partida.gd`, `lutador.gd`, `dados/lutadores/vocalista.tres`,
`dados/golpes/{gutural,pedestal,volta_pedestal,sangria,muro}.tres`, `dados/golpes/combos/vocalista/*.tres`. Bot:
`jogo/bot/bot_poderes.gd`. Screen: `jogo/visao/efeitos/vocalista/`, `poses/vocalista.gd`, `painel.gd` (owed life), `cenas.gd`,
`icones.gd`, `som_luta.gd`, `corpo_ossos.gd`, `escolha.gd`. Art: `arte/modelos/lutadores/vocalista/`, `ferramentas/gerar_sons.py`.
