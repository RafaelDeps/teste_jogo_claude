# Tasks: Craque

**Input**: [plan.md](plan.md), [spec.md](spec.md). Tests come before code (Principle II).

## Phase 1: Rules and bot

- [ ] T001 [US1] Failing tests in testes/regras/test_craque.gd: kick, bounce, loose, parry, first time, bicycle, whistle, touch, forgotten, gap, defeated, new round
- [ ] T002 [US2] Failing tests in testes/regras/test_craque.gd: slide (low, shots, ball), high ball (mark, landing, taken), goal (line, jump, carried, stolen)
- [ ] T003 [US1] [US2] jogo/regras/poderes/craque.gd and its links; dados/golpes/ and dados/lutadores/craque.tres
- [ ] T004 [US3] Data in dados/golpes/combos/craque/; measured with muro_dano = 0
- [ ] T005 Failing tests in testes/bot/test_bot_craque.gd, then jogo/bot/bot_poderes.gd
- [ ] T006 First balance, medium and hard (SC-001, SC-002)

## Phase 2: Body and ball

- [ ] T007 Body: arte/modelos/lutadores/craque/, arte/modelos/lutadores/craque.glb
- [ ] T008 Ball and goal: arte/modelos/lutadores/craque/bola.py
- [ ] T009 Look at both from many sides and fix; pictures in docs/capturas/020/

## Phase 3: On the screen

- [ ] T010 [US1] Failing tests in testes/visao/test_craque_visao.gd, then the ball in jogo/visao/efeitos/craque/ (FR-002, FR-003)
- [ ] T011 [US2] Slide, high ball, goal in jogo/visao/efeitos/craque/; poses in jogo/visao/poses/craque.gd
- [ ] T012 Scenes and line in cenas.gd, icons, sheet, jogo/telas/escolha.gd, TESTE label
- [ ] T013 Sounds: kicks, bounces, net, whistle, in ferramentas/gerar_sons.py
- [ ] T014 [US3] Gestures, effects and one sound per combo; pictures of each in four moments

## Phase 4: Polish

- [ ] T015 Final balance with 100 fights per pair; specs/020-craque/medidas.md
- [ ] T016 Chaos (rules and screen), frames in a fight of four
- [ ] T017 Full test run, recorded fights, docs/CREDITOS.md, aprendizado/, local commit
- [ ] T018 **User**: plays with him and approves (SC-005)
