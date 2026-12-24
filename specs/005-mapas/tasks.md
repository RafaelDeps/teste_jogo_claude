# Tasks: Maps

**Input**: [plan.md](plan.md), [spec.md](spec.md). Tests come before code (Principle II).

## Phase 1: Foundational

- [ ] T001 [P] Failing tests in testes/regras/test_mapa.gd: floor, step, block, slope, gap, fall and return, bounce, turning and swinging blocks, shots, things on the ground, coliseum untouched
- [ ] T002 Create jogo/regras/dados/dados_mapa.gd, bloco_mapa.gd and jogo/regras/mapa.gd; use them in arena.gd, movimento.gd, efeitos.gd and the kits
- [ ] T003 Tests and code for the bots on gaps and blocks in jogo/bot/caminho.gd
- [ ] T004 Camera against solid things in jogo/visao/camera_contas.gd, tests first
- [ ] T005 Shared Blender tools in arte/modelos/mapas/oficina.py (blocks + model from one source) and jogo/visao/mapa_visao.gd

## Phase 2: User Story 1 and 2 - First map and choice

- [ ] T006 [US1] City roofs: arte/modelos/mapas/telhados_cidade.py, jogo/visao/mapas/telhados_cidade.tscn, dados/mapas/telhados_cidade.tres
- [ ] T007 [US2] Map choice in jogo/telas/escolha.gd, tests first

## Phase 3: User Story 3 - The other four

- [ ] T008 [US3] Japanese roofs
- [ ] T009 [US3] Abandoned park
- [ ] T010 [US3] Desert drive-in
- [ ] T011 [US3] Port in the rain
- [ ] T012 [US3] Ambient sound per map

## Phase 4: Polish

- [ ] T013 200 bot matches per map in ferramentas/maratona.gd (SC-001, SC-002)
- [ ] T014 Frames per map with 4 fighters, captures, note in medicoes.md, local commit
- [ ] T015 **GATE**: the user plays and approves
