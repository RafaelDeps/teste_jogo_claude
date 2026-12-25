# Implementation Plan: Navio no Gelo

**Branch**: `001-duelo-arena` | **Date**: 2026-12-25 | **Spec**: [spec.md](spec.md)

## Summary

One Blender script, `arte/modelos/mapas/navio.py`, writes the model, the paints, the scene and `dados/mapas/navio.tres`, like
the other six maps. No new rule: the whale is a block with a vertical `balanca`, the round slab is a round block with `gira`,
the deck of the bow is a block with `rampa`.

## Technical Context

Godot 4.8, GDScript, Blender 5.2 by script, GdUnit4. Budget: 25,000 triangles, 60 fps with 4 fighters at 1080p.

## Constitution Check

| Principle | How |
|---|---|
| I Feel | known jump heights: decks at 2.4 m or less at the climbing points, no slippery ground |
| II Tests first | `testes/regras/test_navio.gd` before the script |
| III Smooth | triangle limit in `test_peso.gd`; frames with four fighters |
| IV Style | large flat planes of ice and steel; red hull against pearl ice and an orange sky |
| V Small | no new block type, no new shader; snow is one more line in `clima.gd` |
| VII Assets | everything made here; ambient sound made by `ferramentas/gerar_ambiente.py` |
| VIII Learning | `aprendizado/mapas.md` read before, updated after |

No violations.

## Research

- **Ground with a lake**: `tem_chao = false` and blocks around the hole, as in the port. Alternative: whole ground and a
  painted lake; rejected, the whale would come out of the floor.
- **Whale**: body block from far below up to its back; lowest top 0.15 m, highest 1.35 m, 9 s. Its tail is another moving
  block in the opposite phase; the spout is drawn on the moving part and hidden under the water at the bottom.
- **Slope**: one long block with `rampa` for the deck of the bow. The hull under it is the same block, so nobody gets under.
- **Strong light on snow**: ground colour near 0.6, and the sun low and orange, so nothing burns to white.

## Layout (metres, x right, z towards the front)

| Piece | Where | Size | Moves |
|---|---|---|---|
| Stern, against the back wall | (-14, -15.5) | 17 x 9, deck 2.4, cabin on top | radar spins |
| Broken middle | x from -5.5 to 2.5 | 8 wide, walk through | - |
| Bow, sloping up to the right | (12.5, -15.5) | 20 x 9, deck 1.3 to 3.6 | - |
| Fallen mast | from stern to bow, over the middle | 0.9 wide, 2.4 high | - |
| Lake | x 4.5 to 19.5, z 5 to 16 | 15 x 11 | - |
| Whale | (9.6, 10.5) | 8 x 3.2 | up and down 1.2 |
| Round slab | (16, 10.5) | 5 wide | turns 0.5 rad/s |
| Camp of the rescuers | left front | tents, sledge, crates, snow tractor | flag, lamp |

## Files

`arte/modelos/mapas/navio.py`, `dados/mapas/navio.tres`, `jogo/visao/mapas/navio.tscn`, `jogo/visao/clima.gd`,
`jogo/telas/mapas.gd`, `ferramentas/gerar_ambiente.py`, `arte/sons/ambiente/navio.wav`,
`arte/texturas/mapas/foto_navio.png`, `testes/regras/test_navio.gd`, `testes/visao/test_peso.gd`, `testes/visao/test_estilo.gd`, `docs/CREDITOS.md`.
