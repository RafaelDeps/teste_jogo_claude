# Tasks: Barracão

**Input**: [plan.md](plan.md), [spec.md](spec.md). Tests come before code (Principle II).

## Phase 1: Tests

- [X] T001 [US1] Failing tests in testes/regras/test_barracao.gd: on the list, area, whole ground (FR-003), every level reached with a double jump, pass under the serpent, two bots end a match
- [X] T002 [US2] Failing tests in testes/regras/test_barracao.gd: lift carries up and down without leaving the ground (FR-004), nobody inside or under it, tambourine carries, jaguar head moves
- [X] T003 [P] Add barracao to the gap search in testes/regras/test_mapas_da_noite.gd and to the triangle limit in testes/visao/test_peso.gd

## Phase 2: User Story 1 - The place

- [X] T004 [US1] Ground, walls, gate, beams and the outside in arte/modelos/mapas/barracao.py
- [X] T005 [US1] Jaguar float, serpent and workshop in arte/modelos/mapas/barracao.py
- [X] T006 [US1] List and picture: jogo/telas/mapas.gd, arte/texturas/mapas/foto_barracao.png

## Phase 3: User Story 2 - What moves

- [X] T007 [US2] Feathered float with lift, tambourine and jaguar head in arte/modelos/mapas/barracao.py

## Phase 4: User Story 3 - Its own face

- [X] T008 [US3] Confetti in jogo/visao/clima.gd, test first in testes/visao
- [X] T009 [US3] Far drum line in ferramentas/gerar_ambiente.py, arte/sons/ambiente/barracao.wav
- [X] T010 [US3] Look at the map from many places and fix what is empty or ugly; pictures in docs/capturas/012/

## Phase 5: Polish

- [X] T011 200 bot matches (SC-001) and 60 of all against all (SC-003), in specs/012-barracao-map/medidas.md
- [X] T012 Frames with 4 fighters at 1080p (SC-002), in specs/012-barracao-map/medidas.md
- [X] T013 Full test run, aprendizado/mapas.md, docs/CREDITOS.md, local commit
- [ ] T014 **User**: plays there and approves (SC-004, SC-005)
