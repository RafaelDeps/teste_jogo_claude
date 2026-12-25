# Tasks: Vocalista

**Input**: [plan.md](plan.md), [spec.md](spec.md). Tests come before code (Principle II).

## Phase 1: Rules and bot

- [X] T001 [US1] Failing tests in testes/regras/test_vocalista.gd: cost, owed life, coming back, drain, bonus, never defeats himself, new round
- [X] T002 [US2] Failing tests in testes/regras/test_vocalista.gd: scream (cone, solid thing, turn, parry, defense), stand (hit, stuck, return, alone, defeated), bleeding, walls (line, ends, jump, carried, crash, defended, stolen)
- [X] T003 [US1] [US2] jogo/regras/poderes/vocalista.gd and its links; dados/golpes/ and dados/lutadores/vocalista.tres
- [X] T004 [US3] Data in dados/golpes/combos/vocalista/; measured with muro_dano = 0
- [X] T005 Failing tests in testes/bot/test_bot_vocalista.gd, then jogo/bot/bot_poderes.gd
- [X] T006 First balance, medium and hard (SC-001, SC-002)

## Phase 2: Body and stand

- [X] T007 Body: arte/modelos/lutadores/vocalista/, arte/modelos/lutadores/vocalista.glb
- [X] T008 Stand and microphone: arte/modelos/lutadores/vocalista/pedestal.py
- [X] T009 Look at both from many sides and fix; pictures in docs/capturas/018/

## Phase 3: On the screen

- [X] T010 [US1] Failing tests in testes/visao/test_vocalista_visao.gd, then the owed life in jogo/visao/painel.gd
- [X] T011 [US2] Scream, stand, bleeding, walls in jogo/visao/efeitos/vocalista/; poses in jogo/visao/poses/vocalista.gd
- [X] T012 Scenes and line in cenas.gd, icons, sheet, jogo/telas/escolha.gd, TESTE label
- [X] T013 Sounds: voice, iron, feedback, crowd, in ferramentas/gerar_sons.py
- [X] T014 [US3] Gestures, effects and one sound per combo; pictures of each in four moments

## Phase 4: Polish

- [X] T015 Final balance with 100 fights per pair; specs/018-vocalista/medidas.md
- [X] T016 Chaos (rules and screen), frames in a fight of four
- [X] T017 Full test run, recorded fights, docs/CREDITOS.md, aprendizado/, local commit
- [ ] T018 **User**: plays with him and approves (SC-005)
