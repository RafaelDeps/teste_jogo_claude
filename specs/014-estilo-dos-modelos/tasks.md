# Tasks: One Style for Every Fighter

**Input**: [plan.md](plan.md), [spec.md](spec.md). Tests come before code (Principle II).

## Phase 1: Tools

- [X] T001 Stylised CC0 base in arte/modelos/lutadores/oficina/base_estilo.blend and head by measures in oficina/cabeca.py
- [X] T002 [P] Hair, curls and beard in blocks in arte/modelos/lutadores/oficina/blocos.py
- [X] T003 [P] Clean, planes and join in arte/modelos/lutadores/oficina/estilo.py
- [X] T004 [P] Painting without noise in arte/modelos/lutadores/oficina/pincel.py
- [X] T005 [P] Proportions per fighter in arte/modelos/lutadores/oficina/proporcao.py and oficina/jogo.py

## Phase 2: User Story 1 - Good to look at in the fight

- [X] T006 [US1] Failing tests in testes/visao/test_estilo.gd: own shader, light, outline, proportion of the head
- [X] T007 [US1] Shaders jogo/visao/shaders/pintado.gdshader and traco.gdshader, jogo/visao/corpo_ossos.gd, arenas
- [X] T008 [US1] Pilot: Tinta in arte/modelos/lutadores/tinta_v2/cara.py

## Phase 3: User Story 2 - Thirteen different people

- [X] T009 [P] [US2] Elementalista, Arsenal, Invocadora, DJ, Ronin: cara.py of each folder
- [X] T010 [P] [US2] Campea, Entregadora, Medica, Sucateiro, Capoeirista, Maldita: cara.py of each folder
- [X] T011 [P] [US2] Sombra and the beast (mask and skull stay): cara.py of each folder
- [X] T012 [US2] Game versions, paintings and weapons of all fourteen
- [X] T013 [US2] Look at each one in the game: body, face, back, choice screen; fix

## Phase 4: User Story 3 - Everything keeps working

- [X] T014 [US3] Combos and powers photographed; loose parts, clipping, weapons in the hand
- [X] T015 [US3] Parry, hit flash, second player colour, fade
- [X] T016 [US3] Four fighters at 1080p at 60 fps with ferramentas/passeio.gd
- [X] T017 [US3] Whole suite without touching rules or recorded fights

## Phase 5: Polish

- [X] T018 [P] docs/CREDITOS.md, arte/modelos/guardados/LEIA-ME.md, gerar.sh of each folder
- [X] T019 [P] aprendizado/estilo.md and aprendizado/modelar-lutadores.md
- [X] T020 Pictures in docs/capturas/014/
- [ ] T021 The user looks at them (SC-004)
