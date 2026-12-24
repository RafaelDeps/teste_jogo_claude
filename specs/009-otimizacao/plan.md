# Implementation Plan: Lighter and Smoother Game

**Branch**: `001-duelo-arena` | **Date**: 2026-12-24 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/009-otimizacao/spec.md`

## Summary

Measured first ([research.md](research.md)). The heat comes from drawing up to 144 frames and from a sky recalculated every frame for
nothing. The hitches come from paintings in a slow format and from loading in the middle of the menus. Four small changes solve most of
it: frame limit, light sky, right format, everything loaded in two loading screens. Code and polygons come after, measured again.

## Technical Context

**Language/Version**: typed GDScript, Godot 4.8; Python 3 and Blender 5.2 for the models

**Primary Dependencies**: none new

**Storage**: one small file in the user folder, the preparation mark

**Testing**: GdUnit4 by `./testar.sh`; frames, energy and look are measured with the game open

**Target Platform**: PC; reference laptop with RTX 3050 6 GB, 144 Hz screen

**Project Type**: desktop game

**Performance Goals**: 60 frames per second and no more, no frame above 50 ms outside loading, energy -40% (duel) and -30% (4)

**Constraints**: same fight, same look, reaction within 50 ms, opening within 10 s (longer only when preparing), fight within 5 s, no loading between menus

**Scale/Scope**: 12 fighters, 6 places, 3 screens, about 500 files kept in memory

## Constitution Check

| Principle | How it is kept |
|---|---|
| I. Fight first | Rules untouched. Reaction measured with the limit before it is accepted |
| II. Test before code | Store, preparation mark, limit, format of the paintings and polygon limits are born from failing tests. Look and smoothness are measured and seen, and the report says so |
| III. 60 frames | The limit is exactly 60, and the reserve grows |
| IV. Attitude | Loading screens have the style of the game and move; no effect is removed |
| V. Little and excellent | Three deliveries, each approved before the next. No quality menu |
| VI. Nothing vanishes | The list of what changes is below. Approved models go to `guardados/` |
| VII. Clean assets | Models come from the scripts in the project; no new asset |

Before research: pass. After design: pass. No exception to justify. The user accepted that an opening which has to prepare the effects
may pass 10 seconds (R5).

## What will change or be replaced

1. Import settings of 16 paintings and of the map photos. The original pictures stay.
2. Sky setting in the coliseum and in the maps.
3. The game opens in a new loading screen instead of straight in the menu.
4. Later, and only after approval of the first: the twelve fighters, their weapons, the beasts and four maps, by lighter ones.

## Project Structure

### Documentation (this feature)

```text
specs/009-otimizacao/
├── spec.md
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── medidas.md        # before and after, filled during the work
└── tasks.md          # by /speckit-tasks
```

No contracts: the game exposes nothing to other programs.

### Source Code (repository root)

```text
project.godot                     # limit of 60, first screen
jogo/telas/
├── estoque.gd                    # store: finds, loads and keeps
├── preparo.gd                    # what to draw once, and the mark
├── carregando.gd / .tscn         # the loading screen, used twice
├── troca.gd                      # from one screen to another, undoing the old one later
├── inicio.gd, escolha.gd         # use it; the opening keeps its fight
└── luta.tscn
jogo/visao/
├── arena.tscn, mapas/*.tscn      # sky
├── luta_visao.gd                 # waits under the curtain
├── efeitos/efeitos_poder.gd      # stock of effects filled a few per frame
└── painel.gd                     # redraw only what changed, if it pays
arte/texturas/**/*.import         # format
arte/modelos/lutadores/*/leve.py  # polygon budget
ferramentas/
├── passeio.gd                    # walks the game and measures every frame
├── energia.gd                    # power of the graphics chip per scene
├── gravar_partidas.gd            # records the matches of FR-006
├── contar_triangulos.py
├── fotografar.gd                 # same pictures before and after
├── comparar_modelos.gd           # old and new side by side
└── medir_quadros.gd              # reaction mode fixed
testes/
├── regras/test_partidas_gravadas.gd + partidas/
├── telas/test_estoque.gd, test_preparo.gd, test_carregando.gd
└── visao/test_peso.gd            # format of the paintings, limit, sky, triangles
```

**Structure Decision**: the same single project. The store lives with the screens and the rules never see it.

## Order

1. **Ground**: recorded matches, measuring tools in the project, reaction tool fixed and measured as it is today.
2. **Delivery 1, calm and smooth (US1, US2)**: limit, sky, format, store, loading screens, preparation, selection in pieces. Measure all.
   **The user plays and approves.**
3. **Delivery 2, code (US1, US2)**: measure, change the largest, keep only what pays.
4. **Delivery 3, models (US3)**: show the numbers of R7 to the user first. One fighter, before and after, **approval**, the other eleven,
   beasts and maps, **final check by the user**.

## Risks

| Risk | Answer |
|---|---|
| The new format changes the look of a painting | Before and after up close for the 8 fighters; the first 4 already use it |
| Pipelines still compile in the first fight | Draw each effect in the real scene, under the cover; check with `passeio.gd -- frio` |
| Video memory with everything loaded | Measure; if it passes 2 GB, keep only the fighters and load maps before the fight |
| The limit adds delay to the controls | Reaction measured before and after; if it passes 50 ms, try fewer frames waiting in the queue |
| Fewer polygons break cloth or face | Face budget untouched, existing cloth and body tests, all moves captured |

## Complexity Tracking

Nothing to justify.
