# Tasks: Lighter and Smoother Game

**Input**: Design documents from `/specs/009-otimizacao/`

**Prerequisites**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md), [data-model.md](data-model.md), [quickstart.md](quickstart.md)

**Tests**: required by the constitution (II). Each test is written first and seen failing. Frames, energy and look are measured or seen
with the game open, plugged in; every number goes to `specs/009-otimizacao/medidas.md`.

**Organization**: by user story. [P] = other files, nothing pending before it. Measurements never run together with anything heavy.

## Phase 1: Setup

**Purpose**: the measuring tools, inside the project

- [X] T001 [P] Create `ferramentas/passeio.gd`: walks opening, selection (all fighters, all maps), loading, entrance and fight; prints per moment frames per second (highest over any second), longest frame and how many passed 25 and 50 ms. Options: `todos` plays 10 full matches that cover the twelve fighters and all maps, `frio` uses empty shader caches in a temporary folder and never touches the real ones. Must also run on the game as it is today
- [X] T002 [P] Create `ferramentas/energia.gd`: power, use, clock and temperature of the graphics chip and share of the processor, in menu, selection, duel and fight of 4; the map is an option; warns when the laptop is on battery
- [X] T003 [P] Create `ferramentas/contar_triangulos.py`: triangles of each `.glb` in `arte/modelos/`, weapons added to their fighter, against the limits of the table "Polygon budget" in [data-model.md](data-model.md)

---

## Phase 2: Foundational (blocks everything else)

**Purpose**: the game as it is today, written down before any change (FR-004, FR-006, FR-007)

- [X] T004 Create `ferramentas/gravar_partidas.gd` and record `testes/regras/partidas/*.json`: every fighter at least once, some on maps with gaps, one fight of 4. Fields as defined in [data-model.md](data-model.md): `RecordedMatch.lutadores`, `RecordedMatch.mapa`, `RecordedMatch.semente`, `RecordedMatch.passos`, `RecordedMatch.resumos`
- [X] T005 Create `testes/regras/test_partidas_gravadas.gd`, which plays every recorded match again and demands the same result; prove that it fails when a rule changes (try one number, then put it back)
- [X] T006 [P] Fix the `resposta` mode of `ferramentas/medir_quadros.gd` for the bodies with bones (it asks for a part that no longer exists)
- [X] T007 Measure today with T001, T002, T003 and T006 (every map in the walk and in the energy; duel, fight of 4 and four copies of the heaviest fighter) and write `specs/009-otimizacao/medidas.md`

**Checkpoint**: today is recorded; from here on every change has something to be compared with.

---

## Phase 3: User Story 1 - The laptop stays calm (Priority: P1) 🎯 MVP

**Goal**: at most 60 frames on every screen and no work thrown away.

**Independent Test**: `ferramentas/energia.gd` shows at least 40% less in the duel and 30% less with 4; no screen passes 61 frames.

### Tests for User Story 1

- [X] T008 [US1] Create `testes/visao/test_peso.gd` with two failing tests: the project limits drawing to 60 and keeps vertical sync; no scene in `jogo/visao/arena.tscn` and `jogo/visao/mapas/` recalculates the sky every frame

### Implementation for User Story 1

- [X] T009 [US1] Limit of 60 frames in `project.godot` (R1, FR-001)
- [X] T010 [US1] Sky in incremental mode in `jogo/visao/arena.tscn` and in the five scenes of `jogo/visao/mapas/` (R2); capture each map before and after with `ferramentas/capturar.gd` and compare
- [X] T011 [US1] Measure the reaction with the limit using `ferramentas/medir_quadros.gd`; if the worst passes 50 ms, reduce the frames waiting in the queue in `project.godot` and measure again (FR-007)
- [X] T012 [US1] Check evenness and edges with `ferramentas/passeio.gd`: one step of the rules per frame, camera turning, window minimized or without focus, limit below 60 keeping the speed of the fight; correct `jogo/visao/luta_visao.gd` if a step is missed (FR-002)
- [X] T013 [US1] Measure energy, frames and processor again and write the gain of each change in `specs/009-otimizacao/medidas.md` (FR-005, SC-001, SC-002)

**Checkpoint**: the laptop is calmer, the look and the fight are the same.

---

## Phase 4: User Story 2 - No hitches from the opening to the end of the fight (Priority: P1)

**Goal**: everything is ready before it is needed, with only two loading screens.

**Independent Test**: `ferramentas/passeio.gd -- todos` shows no frame above 50 ms outside the loading screens and at most one above 25 ms
per minute.

### Tests for User Story 2

- [X] T014 [P] [US2] Add to `testes/visao/test_peso.gd` a failing test: every painting in `arte/texturas/lutadores/` and photo in `arte/texturas/mapas/` is compressed for the graphics chip and has smaller versions
- [X] T015 [P] [US2] Create `testes/telas/test_estoque.gd`, failing: finds all fighters, weapons, beasts, maps, sounds and data; ignores `guardados/`; asking twice gives the same resource; asking before it is ready also works; progress only grows
- [X] T016 [P] [US2] Create `testes/telas/test_preparo.gd`, failing: missing, unreadable or different mark asks for preparation; an equal one does not; closing in the middle leaves no mark
- [X] T017 [P] [US2] Create `testes/telas/test_carregando.gd`, failing: the game opens on the loading screen and goes to the opening menu; selection to fight passes through it; menu to menu and rematch do not (FR-013); the text says why when it is preparing; commands pressed during loading do not leak into the next screen

### Implementation for User Story 2

- [X] T018 [US2] Change the import settings of the 16 paintings of the 8 newer fighters in `arte/texturas/lutadores/*.import` to those of `tinta_cor` and `tinta_relevo`, and of the photos in `arte/texturas/mapas/*.import` (R3); capture the 8 fighters up close and at fight distance before and after in `docs/capturas/009/`
- [X] T019 [US2] Create `jogo/telas/estoque.gd`, loading in the background, with `Estoque.caminhos`, `Estoque.guardado` and `Estoque.pronto` as defined in [data-model.md](data-model.md) (R4)
- [X] T020 [US2] Everything in `jogo/visao/` that loads on first use takes from the store (no change needed there: `load` returns what is already in memory; proved in `testes/telas/test_estoque.gd`)
- [X] T021 [US2] Create `jogo/telas/carregando.tscn` and `jogo/telas/carregando.gd`: style of the game, made from zero, always moving, bar fed by `Estoque.pronto` as defined in [data-model.md](data-model.md); open `project.godot` on it
- [X] T022 [US2] Build the fight under the cover in `jogo/telas/carregando.gd`: scene, map and fighters, with the stock of effects filled a few per frame in `jogo/visao/efeitos/efeitos_poder.gd` (drawing each power again here was tried and changed nothing: T023 is enough); use it in `jogo/telas/escolha.gd`; rematch in `jogo/visao/luta_visao.gd` reuses what is there
- [X] T023 [US2] Create `jogo/telas/preparo.gd`: draws once every map, fighter, power and special during the opening screen and writes the mark at the end, with `PreparationMark.jogo` and `PreparationMark.placa` as defined in [data-model.md](data-model.md) (R5). It may pass 10 seconds, and the screen says that it only happens on a new computer or after an update
- [X] T024 [US2] Change screens without a freeze: `jogo/telas/troca.gd` undoes the old one later, `jogo/telas/inicio.gd` keeps its fight, and the selection is drawn once under the opening curtain (with the store, dressing a fighter takes 3 ms, so none is kept)
- [X] T025 [US2] Run `ferramentas/passeio.gd` normal, `todos` and `frio`; find the cause of each frame above 25 ms, correct it without removing any effect or sound (FR-012), and write cause and proof in `specs/009-otimizacao/medidas.md` (FR-003, SC-003, SC-005). Check that video memory stays under 2 GB; above that, keep only the fighters and load maps before the fight
- [X] T026 [US2] Run `./testar.sh`, all passing with the recorded matches (FR-006, SC-006), and measure energy again
- [X] T027 [US2] **User**: plays, looks at the 8 paintings and approves delivery 1, with the numbers of `specs/009-otimizacao/medidas.md`. Commit only with their ok

**Checkpoint**: the two complaints are solved. This is a complete delivery.

### Code, only where it pays (delivery 2)

- [X] T028 [US2] Measure the processor per piece of the frame in a fight of 4 and list the largest in `specs/009-otimizacao/medidas.md` (R6)
- [X] T029 [US2] `jogo/visao/painel.gd`: redraw only what changed; same pictures in `testes/visao/test_painel.gd`; measure and undo if there is no gain
- [X] T030 [US2] `jogo/visao/pano_ossos.gd`: same movement with less work, existing cloth tests untouched; measure and undo if there is no gain
- [X] T031 [US2] The next largest of T028 in `jogo/visao/`, one at a time, same rule; stop when the next one is worth less than 0.1 ms
- [X] T032 [US2] Run `./testar.sh` and `ferramentas/passeio.gd -- todos` again and write the total gain in `specs/009-otimizacao/medidas.md`. Commit only with the user's ok

---

## Phase 5: User Story 3 - Lighter models that look the same (Priority: P2)

**Goal**: fighters with at most 32 thousand triangles, weapons included; beasts and maps within their limits.

**Independent Test**: `ferramentas/contar_triangulos.py` with every line within the limit; before and after pictures equal at fight distance.

- [X] T033 [US3] **User**: receives the list of models to be replaced and the numbers of R7 in `specs/009-otimizacao/research.md` (almost no gain in heat or hitches) and says whether to go on (FR-011). Answer of 2026-12-24: go on, and they test everything together at the end, so T039 no longer stops the work
- [X] T034 [US3] Copy the approved `.glb` files and paintings of fighters, weapons, beasts and four maps to `arte/modelos/lutadores/guardados/` and `arte/modelos/guardados/`, with a note on how to bring them back; confirm that the store ignores both. Done with a note instead of copies: the old files are in commit `483061a`, and `arte/modelos/guardados/LEIA-ME.md` says how to bring them back
- [X] T035 [US3] Add to `testes/visao/test_peso.gd` failing tests with the limits of the table "Polygon budget" in [data-model.md](data-model.md) (FR-008, FR-009)
- [X] T036 [US3] Create `ferramentas/comparar_modelos.gd`: old and new side by side at fight distance, full body and face, same pose and light, to `docs/capturas/009/`. Done as new modes of `ferramentas/fotografar.gd` plus `ferramentas/lado_a_lado.py`
- [X] T037 [US3] First fighter, the Capoeirista (one of the heaviest): lower the budget in `arte/modelos/lutadores/capoeirista/leve.py`, first what is hidden, inner sides and flat areas (FR-014), face untouched, relief baked again from `pronto.blend`; export body and weapons
- [X] T038 [US3] Check it: cloth and joints in `testes/visao/test_capoeirista_visao.gd` and `testes/visao/test_corpo_ossos.gd`, all moves captured without holes, face equal (FR-010). If 32 thousand breaks the look, the look wins and the user is told
- [X] T039 [US3] **User**: sees before and after of the Capoeirista in `docs/capturas/009/` and approves. The others wait for this. Waived by the user on 2026-12-24: sees everything together in T046
- [X] T040 [P] [US3] Same recipe and check: Campeã, DJ and Ronin in `arte/modelos/lutadores/{campea,dj,ronin}/leve.py`
- [X] T041 [P] [US3] Same recipe and check: Entregadora, Invocadora, Médica and Sucateiro in `arte/modelos/lutadores/{entregadora,invocadora,medica,sucateiro}/leve.py`
- [X] T042 [P] [US3] Same recipe and check: Elementalista, Tinta, Arsenal and Sombra in `arte/modelos/lutadores/{elementos_v2,tinta_v2,arsenal_v2,apostador_v2}/leve.py`
- [X] T043 [P] [US3] Beasts within the limit in `arte/modelos/efeitos/feras.py`; `testes/visao/test_feras.gd` passing; before and after
- [X] T044 [P] [US3] Park, drive-in, port and Japanese roofs within the limit in `arte/modelos/mapas/{parque,drive_in,porto,telhados_japao}.py`; `testes/telas/test_mapas.gd` passing, same floor and gaps; before and after
- [X] T045 [US3] Import, run `./testar.sh`, `ferramentas/contar_triangulos.py`, the walk and the energy (duel, 4, four copies of the heaviest) and write in `specs/009-otimizacao/medidas.md` (SC-004)
- [X] T046 [US3] **User**: checks all models together; a refused one comes back whole from `guardados/`. Commit only with their ok

---

## Phase 6: Polish

- [X] T047 Go through [quickstart.md](quickstart.md) from beginning to end and complete the before and after table in `specs/009-otimizacao/medidas.md`
- [X] T048 [P] Write in `docs/` how a new painting and a new fighter must enter the game (format, triangle limit, `leve.py`), so that the problem does not return
- [ ] T049 **User**: plays for 15 minutes and answers about fans, hitches and look (SC-007), written in `specs/009-otimizacao/medidas.md`. Final commit and push only with their ok

---

## Dependencies & Execution Order

- Phase 1 → Phase 2 → US1 → US2 → US3 → Polish. T007 comes before any change to the game.
- US1 does not need US2. US2 is measured with the limit of US1 on, so it comes after.
- US3 needs only Phase 2 and the store rule of T019, but goes last by decision of the plan, and stops at T033 and T039 until the user answers.
- Inside US2: T018 and T019 → T020 → T021 → T022 and T023 → T024 → T025.
- T008, T014 and T035 write in the same file, in this order.

## Parallel Opportunities

- Phase 1: T001, T002 and T003. Phase 2: T006 while T004 and T005 are done.
- US1: none worth it; the changes are small and each one is measured alone.
- US2: the four tests T014 to T017.
- US3: after T039, T040 to T044, with at most two Blender processes at a time.

## Implementation Strategy

1. **MVP**: Phases 1 to 3. The noise is solved with three small changes.
2. **Delivery 1**: plus T014 to T027. Both complaints solved; the user plays before anything else goes on.
3. **Delivery 2**: T028 to T032, code.
4. **Delivery 3**: US3, if the user still wants it after seeing the numbers.
