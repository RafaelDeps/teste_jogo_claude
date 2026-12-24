# Implementation Plan: Maps

**Branch**: `001-duelo-arena` | **Date**: 2026-12-23 | **Spec**: [spec.md](spec.md)

## Summary

`ConfigLuta.mapa` is empty for the coliseum, which keeps its round code untouched, or a `DadosMapa` made of solid blocks.
One Blender script per map writes the model and the blocks together.

## Constitution Check

I: the feel on flat ground is the same. II: rules in testes/regras/test_mapa.gd first. III: measured per map. V: five maps, one
at a time, each finished before the next. VII: own models; anything borrowed goes to docs/CREDITOS.md. No violations.

## Design

### Data

| `DadosMapa` | Meaning |
|---|---|
| `nome`, `cena` | name on screen, scene that draws it |
| `blocos: Array[BlocoMapa]` | solid things |
| `tem_chao` | ground at height 0 everywhere, or void |
| `limite: Vector2` | half size of the playable rectangle; its border is a wall |
| `queda_altura`, `queda_dano` | where a fall counts and its price |
| `lugares: PackedVector3Array` | start places, first two far apart and facing each other |

| `BlocoMapa` | Meaning |
|---|---|
| `centro`, `tamanho`, `giro` | box: centre of the base, size, turn around the vertical |
| `redondo` | cylinder of diameter `tamanho.x` |
| `rampa` | extra height at the +x side, for sloped roofs |
| `gira` | turns, in radians per second, carrying whoever is on top |
| `balanca`, `periodo` | moves back and forth by this vector, in this many steps |

### Rules (`jogo/regras/mapa.gd`)

- `chao(luta, ponto, pes)`: highest top under the point that is at most a step (0.45 m) above the feet.
- `empurrar(luta, ponto, raio, pes)`: pushes a body out of what is taller than a step.
- `bate(luta, ponto)`: is the point inside something solid (shots, camera).
- `Lutador.chao` holds the floor under the fighter; `no_ar()` compares with it. It stays 0 in the coliseum.
- `Lutador.seguro` is the last place on firm ground, 0.7 m away from any edge.
- Things on the ground use the floor under them. A piece of the ground is lost over the void.

### Bots

After choosing where to walk: gap ahead with floor within a double jump, jump; without it, go around the edge. Tall block
ahead, jump if it can be climbed, or slide along it. Falling over the void with a jump or dash left, use it.

### Camera

The line from the fighter to the camera is walked in steps against `bate`; the camera stops before the first solid thing.

### Visual

`MapaVisao` loads the scene, puts the cartoon materials on it by name, as the coliseum does, and moves what turns or
swings from the same numbers as the rules. Rain, petals and film are in the scene of each map.

## Risks

| Risk | Answer |
|---|---|
| Fighting stops because everybody keeps falling | Small price, wide roofs, narrow gaps, SC-002 |
| Heavy scenery | One light with shadow, joined meshes by material, measured per map |
