# Implementation Plan: Estufa Esquecida

**Branch**: `001-duelo-arena` | **Date**: 2026-12-25 | **Spec**: [spec.md](spec.md)

## Summary

One Blender script, `arte/modelos/mapas/estufa.py`, writes the model, the paints, the scene and `dados/mapas/estufa.tres`, like the other
eight maps. No new rule: the water lilies are blocks with `orbita`, the flower is a block with a vertical `balanca`, the stairs are a `rampa`.

## Technical Context

Godot 4.8, GDScript, Blender 5.2 by script, GdUnit4. Budget: 25,000 triangles, 60 fps with 4 fighters at 1080p.

## Constitution Check

| Principle | How |
|---|---|
| I Feel | pond of 3.8 m, inside one jump; walkway at 2.6 m, inside a double jump |
| II Tests first | `testes/regras/test_estufa.gd` before the script |
| III Smooth | triangle limit in `test_peso.gd`; frames with four fighters |
| IV Style | big plain leaves in two greens, iron in pale mint, strong colour only in flowers and mushrooms |
| V Small | no new block type, no new shader; one more line in the list of things that float in the air (`clima.gd`) |
| VII Assets | everything made here; ambient sound made by `ferramentas/gerar_ambiente.py` |
| VIII Learning | `aprendizado/mapas.md` read before, updated after |

No violations.

## Research

- **Round pond**: `tem_chao = false`. Outside, four slabs around a square hole and 16 turned blocks that close its corners into a circle; inside, a
  round block. The drawing is one single sheet, so nothing flickers.
- **Water lilies**: `gira` with `pivo` in the middle of the island. Radius of the path 6.5 m, 3.2 m wide in a pond of 3.8 m, top 0.12 m below
  the floor: one steps down and up walking. Three of them, one third of the circle apart, one turn in about 24 s.
- **Flower**: 6 m tall block whose base never leaves the floor (rule already learned with the lift of the ship): nobody gets underneath.
- **Mushrooms**: the cap is a round block, the stem is another, thinner. The lowest is climbed with one jump and leads to the next.
- **Toothed plants**: drawings tied to blocks hidden under the floor, as the kites of the rooftop. The jaw is another drawing, on another
  hidden block that goes up and down.
- **Greenhouse**: arches of iron across the whole width, higher than the camera goes; pale panes only near the ground and a few above, so the sky is seen.

## Layout (metres, x right, z towards the back is negative)

| Piece | Where | Size | Moves |
|---|---|---|---|
| Pond | round, centre (0, 0) | radius 4.6 to 8.4 | - |
| Three water lilies | on the pond, path radius 6.5 | 3.2 wide | 24 s a turn |
| Giant flower | centre of the island | 3.6 wide, 0.1 to 2.6 high | 9 s |
| Walkway, west | x -19 to -1.9, z 0 | 2.4 wide, 2.6 high | - |
| Walkway, east | x 1.9 to 15, z 0 | 2.4 wide, 2.6 high | - |
| Gallery, stairs along its front side | left wall, z -7 to 7 | 3 wide, 2.6 high | - |
| Gardener's house | right, (18.5, 0) | 7 x 8, 2.6 high; water tank above | - |
| Three giant mushrooms | front right | 1.0, 1.9 and 2.8 high | - |
| Fallen trunk | front left | 7.5 x 1.5, 1.3 high | - |
| Growing beds and tables | back right | 0.9 high | - |
| Root of the great tree, trunk | back left | trunk 3.6 wide; root 1.2 high | - |
| Toothed plants | outside the four corners | 5 to 7 m tall | sway |

## Files

`arte/modelos/mapas/estufa.py`, `dados/mapas/estufa.tres`, `jogo/visao/mapas/estufa.tscn`, `jogo/telas/mapas.gd`, `jogo/visao/clima.gd`,
`ferramentas/gerar_ambiente.py`, `arte/sons/ambiente/estufa.wav`, `arte/texturas/mapas/foto_estufa.png`, `testes/regras/test_estufa.gd`,
`testes/regras/test_mapas_da_noite.gd`, `testes/visao/test_peso.gd`, `testes/visao/test_estilo.gd`, `docs/CREDITOS.md`.
