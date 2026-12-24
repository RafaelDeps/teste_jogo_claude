# Implementation Plan: Free Aim, Lock-on and Fights of Four

**Branch**: `001-duelo-arena` | **Date**: 2026-12-23 | **Spec**: [spec.md](spec.md)

## Summary

The simulation stops meaning "the other one" and starts meaning "my target" and "my enemies". Commands carry which enemy
is locked and where the camera looks. The visual layer reads the same information to turn the camera and mark the target.

## Technical Context

Same as [001](../001-duelo-arena/plan.md): typed GDScript, Godot 4.8, GdUnit4 through `./testar.sh`, 60 fixed steps.

**Constraint**: a duel driven by the old commands must give the same result, checked against
[base/torneio.txt](base/torneio.txt), recorded before the first change.

## Constitution Check

| Principle | How |
|---|---|
| I. Fight first | Locked, the fight is the one already approved; unlocked, a hit still finds whoever is at arm's reach |
| II. Tests first | Every rule below has its test before the code; the old suite stays as it is |
| III. 60 frames | Measured with 4 fighters under stress |
| V. Little and excellent | No online, no second player, no handicap |
| VI. Nothing lost | Local commits per stage, allowed by the user for this night |

## Design

### Commands

`Comando.alvo`: index of the locked fighter, `SOLTO` (-1) or `SOZINHO` (-2, default). `SOZINHO` lets the simulation keep
the nearest enemy, which in a duel is the only one, so old tests, tools and bots behave the same.
`Comando.olhar`: unit vector of the camera, used only with `SOLTO`.

### Target of a fighter

`Lutador.alvo` is an index or `SOLTO`, updated at the start of each step by `Alvo.escolher`. An invalid lock (defeated,
ally, out of range) becomes the nearest enemy standing.

| Question | Answer |
|---|---|
| `luta.inimigo_de(l)` | the target; when loose, the enemy closest to the line of sight, or the nearest one |
| `luta.inimigos_de(l)` | every standing enemy, nearest first |
| `luta.hostis(a, b)` | different teams |
| `Alvo.ponto(luta, l)` | where a power goes: the target, or a point along `olhar` |

`Alvo.ponto` replaces `inimigo_de(l).posicao` everywhere something is aimed. Areas and shots go through `inimigos_de`.

### Melee when loose

`Combate.golpear` turns to an enemy within 2.8 m and 60° of the camera; otherwise to the camera.

### Teams and rounds

`ConfigLuta.times`: one team per fighter, default `[0, 1]`. `Partida.vitorias` and `vencedor` are per team; in a duel the
team is the index. Two fighters start as today. More start in a circle, team members side by side.

### Who did it

`Lutador.queimado_por` and `Lutador.preso_por` replace "the other one" in burning and in the combo limit.
`Evento.em` says who suffered, for the visual layer.

### Bots

`Bot` scores enemies by distance and by how many others already target them, and reconsiders every second or when the
target falls. With one enemy it draws no random number, so the duel does not change.

### Camera

`CameraContas` keeps the framing of the duel for the lock. Loose, it orbits the player with `giro` and `inclina` from the
mouse. Going from one to the other blends position and target for 0.25 s. `Trava` (visual layer, no node) picks the enemy
by the angle on screen and filters gestures.

### Files

```text
jogo/regras/alvo.gd          new: choice of target and aim
jogo/entrada/trava.gd        new: lock, switch, gesture filter
jogo/visao/camera_contas.gd  loose mode
jogo/visao/luta_visao.gd     N bodies
jogo/visao/painel.gd         bars, target mark, edge arrows
jogo/telas/escolha.gd        N choices
jogo/telas/inicio.gd         format
```

## Risks

| Risk | Answer |
|---|---|
| Old duel changes by accident | Tournament compared line by line after every rule task |
| Camera makes people sick when switching | Turn limit already tested, plus blend |
| Three bots on one player is unfair | Free for all spreads targets; 1x3 is chosen on purpose |
