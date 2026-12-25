# Tasks: Navio no Gelo

**Input**: [plan.md](plan.md), [spec.md](spec.md). Tests come before code (Principle II).

## Phase 1: Tests

- [X] T001 [US1] Failing tests in testes/regras/test_navio.gd: on the list, area, every level reached, through the broken middle, slope of the bow, two bots end a match
- [X] T002 [US2] Failing tests in testes/regras/test_navio.gd: lake is the only gap and its size (FR-003), whale carries and stays above the water (FR-004), slab carries
- [X] T003 [P] Add navio to testes/regras/test_mapas_da_noite.gd, testes/visao/test_peso.gd and testes/visao/test_estilo.gd

## Phase 2: User Story 1 - The place

- [X] T004 [US1] Ice, edges, stern, middle, bow and mast in arte/modelos/mapas/navio.py
- [X] T005 [US1] Camp, list and picture: arte/modelos/mapas/navio.py, jogo/telas/mapas.gd, arte/texturas/mapas/foto_navio.png

## Phase 3: User Story 2 - The lake

- [X] T006 [US2] Whale, round slab, water in arte/modelos/mapas/navio.py

## Phase 4: User Story 3 - Its own face

- [X] T007 [US3] Snow in jogo/visao/clima.gd, test first in testes/visao/test_clima.gd
- [X] T008 [US3] Wind and cracking ice in ferramentas/gerar_ambiente.py, arte/sons/ambiente/navio.wav
- [X] T009 [US3] Look at the map from many places and fix what is empty or ugly; pictures in docs/capturas/015/

## Phase 5: Polish

- [X] T010 200 bot matches (SC-001), 60 of all against all (SC-003), falls (SC-004), in specs/015-navio-map/medidas.md
- [X] T011 Frames with 4 fighters at 1080p (SC-002), in specs/015-navio-map/medidas.md
- [X] T012 Full test run, aprendizado/mapas.md, docs/CREDITOS.md, local commit
- [ ] T013 **User**: plays there and approves (SC-005)
