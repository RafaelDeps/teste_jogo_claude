# Tasks: Maldita

**Input**: [plan.md](plan.md), [spec.md](spec.md). Tests come before code (Principle II).

## Phase 1: Foundation - two forms

- [ ] T001 Failing tests in testes/regras/test_maldita.gd: change by `outra` keeps life and special, swaps attacks, combos, powers and speed; each form keeps its recharges; new round resets
- [ ] T002 Fields `outra` in jogo/regras/dados/dados_lutador.gd (with `validar`) and `furia`, `fera`, `recargas_outra` in jogo/regras/lutador.gd

## Phase 2: User Story 1 - Lose control (rules)

- [ ] T003 [US1] Failing tests in testes/regras/test_maldita.gd: anger given and received, minimum to change, drain, hits give back, come back at zero open and at will not open, no defense nor parry as the beast, interrupted change spends nothing
- [ ] T004 [US1] jogo/regras/poderes/maldita.gd and its links in poder.gd, combate.gd, partida.gd

## Phase 3: User Story 2 - Two kits (rules and bot)

- [ ] T005 [US2] Failing tests in testes/regras/test_maldita.gd: rasgo, coice, bote (gap and wall), uivo, fome (mark, dodge, anger), stolen special
- [ ] T006 [US2] Attacks in dados/golpes/ and the sheets dados/lutadores/maldita.tres and maldita_fera.tres
- [ ] T007 [US2] Failing tests in testes/bot/test_bot_maldita.gd, then jogo/bot/bot_poderes.gd and bot.gd
- [ ] T008 [US2] First balance, medium and hard (SC-001, SC-002)

## Phase 4: The two bodies

- [ ] T009 Woman: arte/modelos/lutadores/maldita/ (body, face, hair, coat, clothes, boots, collar), arte/modelos/lutadores/maldita.glb
- [ ] T010 Beast: arte/modelos/lutadores/maldita_fera/ (hide, embers, skull, horns, mane, claws), arte/modelos/lutadores/maldita_fera.glb
- [ ] T011 Look at both from many sides, faces included, and fix; pictures in docs/capturas/013/

## Phase 5: On the screen

- [ ] T012 [US1] Failing tests in testes/visao/test_maldita_visao.gd, then the two bodies in jogo/visao/lutador_visao.gd and the change with its effect
- [ ] T013 [US2] Effects of the powers in jogo/visao/efeitos/maldita/, poses in jogo/visao/poses/maldita.gd, scenes and line in cenas.gd
- [ ] T014 [US2] Icons, panel with anger, sheet, jogo/telas/escolha.gd, TESTE label
- [ ] T015 [US2] Sounds of the powers and voices of the beast in ferramentas/gerar_sons.py

## Phase 6: User Story 3 - Fourteen attacks

- [ ] T016 [US3] Data in dados/golpes/combos/maldita/ and maldita_fera/; measured with muro_dano = 0
- [ ] T017 [US3] Gestures, effects and one sound per attack; page COMBOS with the two lists
- [ ] T018 [US3] Pictures of each attack in four moments

## Phase 7: Polish

- [ ] T019 Final balance with 100 fights per pair; specs/013-maldita/medidas.md
- [ ] T020 Chaos (rules and screen), marathon, frames in a fight of four with the change
- [ ] T021 Full test run, recorded fights, docs/CREDITOS.md, aprendizado/, local commit
- [ ] T022 **User**: plays with her and approves (SC-005)
