# Implementation Plan: One Style for Every Fighter

**Branch**: `001-duelo-arena` | **Date**: 2026-12-25 | **Spec**: [spec.md](spec.md)

## Summary

The dense models are kept as the source of clothes and weapons. A new step, `cara.py`, takes `pronto.blend`, removes the realistic
head, smooths cloth and skin into wide planes, puts a stylised head sculpted from a sheet of measures, and saves `novo.blend`. The
old light step (`leve.py`) runs on top of it, bends the proportions by bone weight and bakes clean painted textures. In the game,
fighters get their own shader, and the arena outline stops drawing on top of them.

## Technical Context

Blender 5.2 by script, Godot 4.8 (Forward+), GdUnit4. 20 to 32 thousand triangles per fighter, two 2048 paintings.

## Constitution Check

| Principle | How |
|---|---|
| I Feel | no rule, number, pose or timing is touched |
| II Tests first | `testes/visao/test_estilo.gd` (shader, light, outline, proportion) before the change in the game |
| III Smooth | same triangle and texture limits; one shader pass less noisy than before; measured with four fighters |
| IV Style | the reason for the feature |
| V Small | one shared set of tools in `oficina/`; each fighter is one file of measures |
| VII Assets | base heads are CC0 from the Blender Studio, credited; everything else is made here |
| VIII Learning | `aprendizado/estilo.md`, `modelar-lutadores.md` |

No violations.

## Research

- **Why did they look strange?** Real anatomy (pores, wrinkles, small eyes) under a cartoon outline. The brain reads "almost
  human". Measured by photographing each one in the light of the game: the noise came from three layers, dirt painted on every
  material, bumps finer than a pixel, and the screen outline drawing every fold.
- **Fix the old heads or make new ones?** New. Pushing a realistic scan keeps the realistic planes. The stylised CC0 heads have
  the big planes already; a sheet of about forty measures makes each one a different person.
- **Hair**: a few thick blocks with one ridge and a sharp tip, curls as fat spirals. Strands were the worst noise of all.
- **Neck**: the old skin is pulled inside the new neck and the foot of the new neck sinks into the old skin. A cut at one height
  always left a collar.
- **Proportion** is applied to the light mesh by the weight of each bone, so the 400 poses keep working.
- **Light**: `GANHO` was 1.5 to rescue dirty dark paint; with clean paint it is 1.0.

## Structure

`arte/modelos/lutadores/oficina/`: `base_estilo.blend`, `cabeca.py` (head from a sheet), `blocos.py` (hair, curls, beard),
`estilo.py` (clean, planes, join), `pincel.py` (paint), `proporcao.py` (table per fighter), `retrato.py` (photo).
`arte/modelos/lutadores/<id>/cara.py`: one per fighter. `jogo/visao/shaders/pintado.gdshader`, `traco.gdshader`;
`jogo/visao/corpo_ossos.gd`; `testes/visao/test_estilo.gd`.

Old models: commit `766dfb0`, explained in `arte/modelos/guardados/LEIA-ME.md`.
