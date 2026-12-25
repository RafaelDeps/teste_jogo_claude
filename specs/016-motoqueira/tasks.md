# Tasks: Motoqueira

**Input**: [plan.md](plan.md), [spec.md](spec.md). Tests come before code (Principle II).

## Phase 1: Rules and bot

- [x] T001 [US1] Failing tests in testes/regras/test_motoqueira.gd: ride, steering limit, each enemy once, wall, gap, defended, parried, hit, spin brake
- [x] T002 [US2] Failing tests in testes/regras/test_motoqueira.gd: lasso (side asked, no side, solid thing, fire), wheelie (front, back, fall), gasoline, globe (mark, dodge, two inside, end on solid ground), stolen globe
- [x] T003 [US1] [US2] jogo/regras/poderes/motoqueira.gd and its links; dados/golpes/ and dados/lutadores/motoqueira.tres
- [x] T004 [US3] Data in dados/golpes/combos/motoqueira/; measured with muro_dano = 0
- [x] T005 Failing tests in testes/bot/test_bot_motoqueira.gd, then jogo/bot/bot_poderes.gd
- [x] T006 First balance, medium and hard (SC-001, SC-002)

## Phase 2: Body and motorcycle

- [X] T007 Body: arte/modelos/lutadores/motoqueira/, arte/modelos/lutadores/motoqueira.glb
- [X] T008 Motorcycle and chain: arte/modelos/lutadores/motoqueira/moto.py
- [X] T009 Look at both from many sides and fix; pictures in docs/capturas/016/

## Phase 3: On the screen

- [X] T010 [US1] Failing tests in testes/visao/test_motoqueira_visao.gd, then the ride: motorcycle, posture, fire, smoke
- [X] T011 [US2] Lasso, wheelie, globe in jogo/visao/efeitos/motoqueira/; poses in jogo/visao/poses/motoqueira.gd
- [X] T012 Scenes and line in cenas.gd, icons, sheet, jogo/telas/escolha.gd, TESTE label
- [X] T013 Sounds: engine, brake, chain, globe, in ferramentas/gerar_sons.py
- [X] T014 [US3] Gestures, effects and one sound per combo; pictures of each in four moments

## Phase 4: Polish

- [X] T015 Final balance with 100 fights per pair; specs/016-motoqueira/medidas.md
- [X] T016 Chaos (rules and screen), frames in a fight of four
- [X] T017 Full test run, recorded fights, docs/CREDITOS.md, aprendizado/, local commit
- [ ] T018 **User**: plays with her and approves (SC-005)
