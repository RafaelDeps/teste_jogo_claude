# Tasks: Estufa Esquecida

**Input**: [plan.md](plan.md), [spec.md](spec.md). Tests come before code (Principle II).

## Phase 1: Tests

- [x] T001 [US1] Failing tests in testes/regras/test_estufa.gd: on the list, area, pond and its size (FR-003), one jump crosses it, walkway over it (FR-004), every level reached, stairs, two bots end a match
- [x] T002 [US2] Failing tests in testes/regras/test_estufa.gd: water lily carries and passes under the walkway, flower goes from the floor to the walkway and nobody gets underneath
- [x] T003 [P] Add estufa to testes/regras/test_mapas_da_noite.gd, testes/visao/test_peso.gd and testes/visao/test_estilo.gd

## Phase 2: User Story 1 - The place

- [x] T004 [US1] Floor, pond, island, walkway, gallery, house in arte/modelos/mapas/estufa.py
- [x] T005 [US1] Mushrooms, trunk, beds, tree, list and picture: arte/modelos/mapas/estufa.py, jogo/telas/mapas.gd, arte/texturas/mapas/foto_estufa.png

## Phase 3: User Story 2 - The rides

- [x] T006 [US2] Water lilies and flower in arte/modelos/mapas/estufa.py

## Phase 4: User Story 3 - Its own face

- [x] T007 [US3] Iron and glass, toothed plants, forest outside in arte/modelos/mapas/estufa.py; pollen in jogo/visao/clima.gd
- [x] T008 [US3] Drips, frogs, insects and birds in ferramentas/gerar_ambiente.py, arte/sons/ambiente/estufa.wav
- [x] T009 [US3] Look at the map from many places and fix what is empty or ugly; pictures in docs/capturas/019/

## Phase 5: Polish

- [x] T010 200 bot matches (SC-001), 60 of all against all (SC-003), falls (SC-004), in specs/019-estufa-map/medidas.md
- [x] T011 Frames with 4 fighters at 1080p (SC-002), in specs/019-estufa-map/medidas.md
- [x] T012 Full test run, aprendizado/mapas.md, docs/CREDITOS.md, local commit
- [ ] T013 **User**: plays there and approves (SC-005)
