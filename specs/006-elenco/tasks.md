# Tasks: Six New Fighters

**Input**: [plan.md](plan.md), [spec.md](spec.md). Tests come before code (Principle II).

Each fighter has the same five tasks: **a** tests and rules with data, **b** bot and balance, **c** body with skeleton and
textures, **d** poses, effects, sounds and scenes, **e** captures and local commit.

## Phase 1: Foundational

- [ ] T001 Tests in testes/regras/test_condicoes.gd and jogo/regras/condicoes.gd: slow, poison, mark, credit, end of round
- [ ] T002 Selection screen for more fighters in jogo/telas/escolha.gd, tests first

## Phase 2: Fighters

- [ ] T003 [US1] Invocadora **a**: testes/regras/test_invocadora.gd, jogo/regras/poderes/invocadora.gd, dados/
- [ ] T004 [US1] Invocadora **b**
- [ ] T005 [US1] Invocadora **c**: arte/modelos/lutadores/invocadora/, with wolf, bear and storm beast
- [ ] T006 [US1] Invocadora **d**: jogo/visao/efeitos/invocadora/
- [ ] T007 [US1] Invocadora **e**
- [ ] T008 [US2] DJ **a** and **b**
- [ ] T009 [US2] DJ **c**, **d** and **e**
- [ ] T010 [US3] Ronin **a** and **b**
- [ ] T011 [US3] Ronin **c**, **d** and **e**
- [ ] T012 [US4] Campea **a** and **b**
- [ ] T013 [US4] Campea **c**, **d** and **e**
- [ ] T014 [US5] Entregadora **a** and **b**
- [ ] T015 [US5] Entregadora **c**, **d** and **e**
- [ ] T016 [US6] Medica **a** and **b**
- [ ] T017 [US6] Medica **c**, **d** and **e**

## Phase 3: Polish

- [ ] T018 Tournament with every pair, balance until SC-001
- [ ] T019 Silhouettes, frames, notes in medicoes.md
- [ ] T020 **GATE**: the user plays each one and approves
