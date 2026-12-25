# Tasks: Laje das Pipas

**Input**: [plan.md](plan.md), [spec.md](spec.md). Tests come before code (Principle II).

## Phase 1: Tests

- [x] T001 [US1] Failing tests in testes/regras/test_laje.gd: on the list, area, gap and its size (FR-003), one jump crosses it, crossings (FR-004), every level reached, two bots end a match
- [x] T002 [US2] Failing tests in testes/regras/test_laje.gd: kite carries, lift is level with both roofs and passes over heads
- [x] T003 [P] Add laje to testes/regras/test_mapas_da_noite.gd, testes/visao/test_peso.gd and testes/visao/test_estilo.gd

## Phase 2: User Story 1 - The place

- [x] T004 [US1] Floors, alley, crossings, both houses in arte/modelos/mapas/laje.py
- [x] T005 [US1] Barbecue, yard, speakers, list and picture: arte/modelos/mapas/laje.py, jogo/telas/mapas.gd, arte/texturas/mapas/foto_laje.png

## Phase 3: User Story 2 - The rides

- [x] T006 [US2] Giant kite and lift in arte/modelos/mapas/laje.py

## Phase 4: User Story 3 - Its own face

- [x] T007 [US3] Hill of houses, city below, kites in the sky in arte/modelos/mapas/laje.py
- [x] T008 [US3] Wind, distant beat and birds in ferramentas/gerar_ambiente.py, arte/sons/ambiente/laje.wav
- [x] T009 [US3] Look at the map from many places and fix what is empty or ugly; pictures in docs/capturas/017/

## Phase 5: Polish

- [x] T010 200 bot matches (SC-001), 60 of all against all (SC-003), falls (SC-004), in specs/017-laje-map/medidas.md
- [x] T011 Frames with 4 fighters at 1080p (SC-002), in specs/017-laje-map/medidas.md
- [x] T012 Full test run, aprendizado/mapas.md, docs/CREDITOS.md, local commit
- [ ] T013 **User**: plays there and approves (SC-005)
