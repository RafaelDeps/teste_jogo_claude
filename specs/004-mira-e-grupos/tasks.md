# Tasks: Free Aim, Lock-on and Fights of Four

**Input**: [plan.md](plan.md), [spec.md](spec.md). Tests come before code (Principle II).

## Phase 1: Setup

- [X] T001 Record the duel tournament in specs/004-mira-e-grupos/base/torneio.txt before any change in jogo/

## Phase 2: Foundational

- [X] T002 [P] Failing tests in testes/regras/test_alvo.gd: nearest by default, kept while standing, loose, invalid lock, allies never chosen, aim point locked and loose
- [X] T003 [P] Failing tests in testes/regras/test_times.gd: 2 to 4 fighters, start places, allies unharmed by hit, shot, area, paint and pull; area hits each enemy once; burn credit; last team standing; draw; time by share of life; defeated fighter's things leave
- [X] T004 Create jogo/regras/alvo.gd, add target and look to jogo/regras/comando.gd and jogo/regras/lutador.gd, teams to jogo/regras/config_luta.gd
- [X] T005 Make jogo/regras/luta.gd, partida.gd, arena.gd and combate.gd work for N fighters
- [X] T006 Move every kit in jogo/regras/poderes/ from "the other one" to target, aim point and enemies
- [X] T007 Compare the tournament with the base: identical

## Phase 3: User Story 1 - Look freely and lock on

- [X] T008 [P] [US1] Failing tests in testes/entrada/test_trava.gd and testes/visao/test_camera.gd for lock, unlock, loose camera and blend
- [X] T009 [US1] Input actions in project.godot, mouse and right stick in jogo/entrada/leitor.gd, lock in jogo/entrada/trava.gd
- [X] T010 [US1] Loose camera in jogo/visao/camera_contas.gd and camera_luta.gd, target mark in jogo/visao/painel.gd, turn speed in jogo/telas/menu_luta.gd
- [X] T011 [US1] Walking, turning and dash poses in every direction in jogo/visao/lutador_visao.gd

## Phase 4: User Story 2 - Fights of four

- [X] T012 [P] [US2] Failing tests in testes/telas/ for format and choice of up to 4 fighters
- [X] T013 [US2] N bodies in jogo/visao/luta_visao.gd, abertura.gd, golpe_final.gd and the kit visuals
- [X] T014 [US2] Format in jogo/telas/inicio.gd and choice in jogo/telas/escolha.gd
- [X] T015 [US2] Target choice of the bots in jogo/bot/bot.gd, tests in testes/bot/test_bot_times.gd

## Phase 5: User Stories 3 and 4 - Switching and reading

- [X] T016 [US3] Tests and code for switching by key, wheel, touchpad and stick
- [X] T017 [US4] Bars per fighter, edge arrows and watching an ally after falling

## Phase 6: Polish

- [X] T018 500 matches per format in ferramentas/torneio_grupo.sh (SC-003, SC-005)
- [X] T019 Frames with 4 fighters under stress, walk through the game, captures
- [X] T020 Suite, note in specs/004-mira-e-grupos/medicoes.md, local commit
- [X] T021 **GATE**: the user plays and approves (approved by the user on 2026-12-24: "everything approved", answering about the 8 new fighters, the maps, the aim and the sounds)
