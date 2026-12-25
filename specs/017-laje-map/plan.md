# Implementation Plan: Laje das Pipas

**Branch**: `001-duelo-arena` | **Date**: 2026-12-25 | **Spec**: [spec.md](spec.md)

## Summary

One Blender script, `arte/modelos/mapas/laje.py`, writes the model, the paints, the scene and `dados/mapas/laje.tres`, like the
other seven maps. No new rule: the giant kite and the lift are blocks with a horizontal `balanca`, the stairway is a `rampa`.

## Technical Context

Godot 4.8, GDScript, Blender 5.2 by script, GdUnit4. Budget: 25,000 triangles, 60 fps with 4 fighters at 1080p.

## Constitution Check

| Principle | How |
|---|---|
| I Feel | alley of 3.8 m, inside one jump with speed; roofs at 2.4 m, inside a double jump |
| II Tests first | `testes/regras/test_laje.gd` before the script |
| III Smooth | triangle limit in `test_peso.gd`; frames with four fighters |
| IV Style | flat painted walls, raw brick, long shadows; the only clear sky of the game |
| V Small | no new block type, no new shader |
| VII Assets | everything made here; ambient sound made by `ferramentas/gerar_ambiente.py` |
| VIII Learning | `aprendizado/mapas.md` read before, updated after |

No violations.

## Research

- **Alley**: `tem_chao = false` and four floor blocks around it, as in the lake of the ship. The street is only drawn, 5.5 m below.
- **Giant kite**: block 0.5 m thick with the top 0.3 m above the floor, so one steps on it walking. It fills the alley but for 0.3 m
  on each side: nobody falls beside it by accident.
- **Lift**: bottom at 2.1 m, above the chest of whoever is on the floor (rule already in `Mapa.empurrar`), top level with both roofs.
- **Kites in the sky**: drawings tied to hidden blocks under the street, the trick already used by the penguins of the ship.
- **Sky**: same shader, turquoise above and gold below, low sun on the right at the back; the hill climbs on the left.

## Layout (metres, x right, z towards the front)

| Piece | Where | Size | Moves |
|---|---|---|---|
| Alley | x -2.2 to 1.6, whole depth; branch x 1.6 to 13, z 6 to 9.4 | 3.8 and 3.4 wide | - |
| Fixed crossings | z -14 (planks), z 14.5 (slab), branch: x 2.35 (slab), x 8 (planks) | 1.8, 3, 1.5, 1.6 wide | - |
| Giant kite | in the alley, z -8 to 8 | 3.2 x 4.2 | 13 s |
| Left house, with stairway and water tank | (-18, -14) | 12 x 12, 2.4 high; upper room 4.4 | - |
| Right house, with a second floor | (18, -14.5) | 12 x 11, 2.4 high; 4.2 above | - |
| Lift | z -12, from house to house | 3.6 x 3.0 | 15 s |
| Barbecue: plastic pool, awning, table | left front | awning 2.6 high | - |
| Wall of speakers and dance floor | right front | 2.8 high | cones beat |
| Yard with a snooker table and a wall being built | right, middle | open, 20 x 14 | - |

## Files

`arte/modelos/mapas/laje.py`, `dados/mapas/laje.tres`, `jogo/visao/mapas/laje.tscn`, `jogo/telas/mapas.gd`,
`ferramentas/gerar_ambiente.py`, `arte/sons/ambiente/laje.wav`, `arte/texturas/mapas/foto_laje.png`,
`testes/regras/test_laje.gd`, `testes/regras/test_mapas_da_noite.gd`, `testes/visao/test_peso.gd`, `testes/visao/test_estilo.gd`,
`docs/CREDITOS.md`.
