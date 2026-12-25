# Implementation Plan: Craque

**Branch**: `001-duelo-arena` | **Date**: 2026-12-25 | **Spec**: [spec.md](spec.md)

## Summary

One more kit (`KitCraque`). New in the rules: a ball with its own physics (bounce on walls and ground, gravity, friction) that
belongs to one fighter; a run to a moving point; a goal and a line.

## Technical Context

Godot 4.8, GDScript, Blender 5.2 by script, GdUnit4. Deterministic at 60 steps per second. 32,000 triangles, ball included.

## Constitution Check

| Principle | How |
|---|---|
| I Feel | the same button always does the useful thing: kick, run and kick, or whistle; touching the ball makes it ready |
| II Tests first | `testes/regras/test_craque.gd`, `testes/bot/test_bot_craque.gd`, `testes/visao/test_craque_visao.gd` before the code |
| III Smooth | ball and goal are meshes built in the loading; the crowd of 018 is not used |
| IV Style | flow of 014, planes and blocks, closed mouth |
| V Small | no new field in `Lutador`; the ball is an `Efeito`; reuses `Efeitos.esmagar`, `Mapa.empurrar`, `Mapa.chao`, `KitSucateiro.debaixo` |
| VII Assets | mannequin CC0 already used by the others; everything else made here |
| VIII Learning | `aprendizado/lutador-novo.md`, `modelar-lutadores.md`, `sons.md`, `animacao-e-efeitos.md` |

No violations.

## Research

- **Ball**: no effect while it is at his foot; `BOLA` when it is out. Phases: hot (straight, no gravity, bounces up to 3 times),
  loose (gravity 32, ground gives back 55%, wall 60%, friction), high (follows its mark), called (flies to him, hurts nobody).
  `numero` keeps whose ball it is, because a parry changes `dono` for a while.
- **Bounce**: the wall comes from `Mapa.empurrar`, the ground from `Mapa.chao`. After it the ball turns up to 30 degrees towards the
  nearest enemy and gains 18% of damage per bounce.
- **Run**: up to 5.5 m during the warning of the kick, following the ball; stops at gaps. If the ball is high he jumps to it.
- **High ball**: the mark is its own effect (`QUEDA`), so bots and pictures treat it as any area on the ground.
- **Goal**: one effect (`GOL`); the front of the huge ball is a function of its age, as in the walls of 018.

## Data

Attacks (first values; final ones in `medidas.md`):

| Attack | prep / active / recovery | Damage | Notes |
|---|---|---|---|
| `chutao` | 12 / 4 / 14 | 90 | 23 m/s, up to 17 m; recharge 210 |
| `primeira` | 14 / 4 / 12 | 105, +25% in the air | 26 m/s; recharge 150 |
| `assobio` | 8 / 2 / 8 | 0 | ball comes at 26 m/s |
| `carrinho` | 11 / 16 / 18 | 85 | slides 6 m, throws up; recharge 300 |
| `balao` | 13 / 4 / 14 | 115 | falls 50 steps later, radius 1.7; recharge 420 |
| `golaco` | special, run-up 46 steps, ball 26 m/s | 60 + 330 | goal up to 7 m behind the enemy |

### Combos

| Name | Command | |
|---|---|---|
| EMBAIXADINHA | L L L L | keeps the ball up on the enemy, 4 touches |
| PEDALADA | L ... L L | step-overs, spins and kicks |
| ELÁSTICO | L P L L | the ball goes and comes back, twice |
| VOLEIO | P ... L P | full volley; the strongest |
| DE LETRA | P P | heel behind the leg that lifts (up) |
| ar: CABEÇADA | ar: L L ... L | header with the whole body |
| ar: BICICLETA | ar: P L P | bicycle kick that sends to the ground (down) |

## Files

Rules: `jogo/regras/poderes/craque.gd`, links in `poder.gd`, `especial.gd`, `efeitos.gd`, `efeito.gd`, `movimento.gd`,
`combate.gd`, `dados/lutadores/craque.tres`, `dados/golpes/{chutao,primeira,assobio,carrinho,balao,golaco}.tres`,
`dados/golpes/combos/craque/*.tres`. Bot: `jogo/bot/bot_poderes.gd`, `bot.gd`. Screen: `jogo/visao/efeitos/craque/`,
`poses/craque.gd`, `cenas.gd`, `icones.gd`, `som_luta.gd`, `corpo_ossos.gd`, `escolha.gd`. Art:
`arte/modelos/lutadores/craque/`, `ferramentas/gerar_sons.py`.
