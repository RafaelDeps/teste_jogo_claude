# Implementation Plan: Barracão

**Branch**: `001-duelo-arena` | **Date**: 2026-12-24 | **Spec**: [spec.md](spec.md)

## Summary

One Blender script, `arte/modelos/mapas/barracao.py`, writes the model, the paints, the scene and `dados/mapas/barracao.tres`,
like the other five maps. No new rule: the lift is a block with a vertical `balanca`, whose body goes below the ground so
nobody gets under it.

## Technical Context

Godot 4.8, GDScript, Blender 5.2 by script, GdUnit4. Budget: 25,000 triangles, 60 fps with 4 fighters at 1080p.

## Constitution Check

| Principle | How |
|---|---|
| I Feel | flat ground and known jump heights: decks of 1.2 m, second level +1.3 m, no step between 0.45 and 0.6 m |
| II Tests first | `testes/regras/test_barracao.gd` before the script |
| III Smooth | triangle limit in `test_peso.gd`; frames with four fighters |
| IV Style | cartoon paints of the other maps; warm work lights against magenta and turquoise feathers |
| V Small | no new block type, no new shader |
| VII Assets | everything made here; ambient sound made by `ferramentas/gerar_ambiente.py` |
| VIII Learning | `aprendizado/mapas.md` read before, updated after |

No violations.

## Research

- **Lift**: `BlocoMapa.balanca` accepts any vector; `Mapa.levar` moves in y. Decision: block 6 m tall with the base below
  the ground. Alternative: a thin platform with a rule for who is under it; rejected, needs new rules and a way to crush.
- **Arches of the serpent**: boxes that follow the curve, about 0.9 m each. Alternative: a new curved block; rejected (V).
- **Confetti**: the falling leaves of `clima.gd` with several colours. The material must exist before the fight, as the
  other weathers do.
- **Open roof**: beams and hanging lamps only, so the camera, the moon and the sun of the shadows are free.

## Layout (metres, x right, z towards the front)

| Piece | Where | Size | Moves |
|---|---|---|---|
| Jaguar float | (-11.5, -10) | deck 15 x 8 x 1.2, back level 2.5 | head up and down 0.3 |
| Feathered float, against the back wall so nobody fights across it | (12, -15.5) | deck 12 x 9 x 1.2, lift 4.4 wide | lift from 1.5 to 5.1 |
| Fire serpent | (12.5, 8) | three curves, 3.4 high | - |
| Tambourine | (-12.5, 8.5) | 9 wide, 0.42 high | turns 0.5 rad/s |
| Workshop | middle and corners | foam blocks, benches, drums, costume racks | - |

## Files

`arte/modelos/mapas/barracao.py`, `dados/mapas/barracao.tres`, `jogo/visao/mapas/barracao.tscn`, `jogo/visao/clima.gd`,
`jogo/telas/mapas.gd`, `ferramentas/gerar_ambiente.py`, `arte/sons/ambiente/barracao.wav`,
`arte/texturas/mapas/foto_barracao.png`, `testes/regras/test_barracao.gd`, `testes/visao/test_peso.gd`, `docs/CREDITOS.md`.
