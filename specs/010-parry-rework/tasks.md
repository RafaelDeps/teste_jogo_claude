# Tasks: Parry on its own key and chip damage

**Input**: Design documents from `specs/010-parry-rework/`

**Prerequisites**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md), [data-model.md](data-model.md), [contracts/controls.md](contracts/controls.md)

**Tests**: mandatory (Constitution II). Each test is seen failing for the right reason before the code.

**Format**: `[ID] [P?] [Story] Description`. [P] = can run together with its neighbors.

## Phase 1: Setup

- [X] T001 Read `aprendizado/regras-e-codigo.md`, `equilibrio.md`, `animacao-e-efeitos.md`, `sons.md`, `testes.md` and `desempenho.md`
- [X] T002 Keep a copy of the game as it is with `aprendizado/scripts/copiar.sh`, for the before of pictures, parry counts and tournament

## Phase 2: Foundational

- [X] T003 Replace the values in `jogo/regras/dados/dados_gerais.gd`, `dados/geral.tres` and `testes/apoio/ajuda.gd` with those of data-model.md (`DadosGerais.parry_janela`, `DadosGerais.parry_erro`, `DadosGerais.defesa_passa_poder`, `DadosGerais.defesa_passa_comum`), with their validation tested in `testes/regras/test_dados.gd`
- [X] T004 Add `APARAR` and `e_poder` in `jogo/regras/comando.gd`, `APARANDO` and `aparando()` in `jogo/regras/lutador.gd`, `PARRY_ABRIU` and `PARRY_ERROU` in `jogo/regras/evento.gd`, all at the end of their lists

**Checkpoint**: the project compiles; the stories can start.

## Phase 3: User Story 1 - Parry with its own key (P1)

**Goal**: G parries, Ctrl only defends, a miss leaves an opening.

**Independent Test**: `testes/regras/test_parry.gd` against a dummy that repeats one attack.

- [X] T005 [US1] Rewrite `testes/regras/test_parry.gd` and the parry part of `testes/regras/test_defesa.gd`: the 15 steps, 1,000 defended hits without a parry, miss, opening, defense held, key held, air, volley, renewal, act at once, memory, new round. See them fail
- [X] T006 [US1] Rewrite `testes/regras/test_parry_poderes.gd` and the loose cases in `test_apostador.gd`, `test_dados_sombra.gd`, `test_buraco_negro.gd`, `test_ronin.gd` and `test_invocadora.gd` in `testes/regras/`
- [X] T007 [US1] Implement opening, success and miss in `jogo/regras/combate.gd`, `movimento.gd` and `partida.gd`; remove `passos_sem_defender`, `segurava_defesa` and `parry_livre` from `jogo/regras/lutador.gd`
- [X] T008 [US1] Review every place in `jogo/regras/poderes/` that asks for `DEFENDENDO` or the parry (`efeitos.gd`, `sucateiro.gd`, `entregadora.gd`, `ronin.gd`, `invocadora.gd`)
- [X] T009 [US1] Test in `testes/entrada/test_leitor.gd`, then G, F and the controller buttons in `project.godot` and `jogo/entrada/leitor.gd`, following contracts/controls.md

**Checkpoint**: parry playable against the dummy.

## Phase 4: User Story 3 - Chip damage (P2)

**Goal**: abilities take 30% through the defense, common attacks nothing.

**Independent Test**: defend one common attack and one ability and compare life.

- [X] T010 [US3] Tests in `testes/regras/test_defesa.gd`: common attack 0, ability 30%, several hits add up to 30%, chip can end a round, does not stun nor count in the combo, every attack of `dados/golpes` classified. See them fail
- [X] T011 [US3] Implement `Combate._defender` in `jogo/regras/combate.gd` with `DadosGerais.defesa_passa_poder` and `DadosGerais.defesa_passa_comum` from data-model.md

## Phase 5: User Story 4 - Bots that use both (P2)

**Goal**: bots parry with the new action, dodge what cannot be parried and punish a miss.

**Independent Test**: `testes/bot/test_bot_parry.gd` counts per difficulty.

- [X] T012 [US4] Rewrite `testes/bot/test_bot_parry.gd` (easy never, hard twice medium, medium 0.5 to 3 per round of both) and add: presses in the middle of the window, punishes a miss, prefers dodging an ability that cannot be parried. See them fail
- [X] T013 [US4] Implement in `jogo/bot/bot.gd`, `jogo/bot/dados_bot.gd`, `jogo/bot/caminho.gd` and `dados/bot/*.tres` (`DadosBot.parry` of data-model.md)

**Checkpoint**: a whole match against the bot follows the new rules.

## Phase 6: User Story 2 - Tell a parry from a defense (P1)

**Goal**: blue only in the parry, own pose, sounds and orange chip.

**Independent Test**: pictures of the twelve without the panel.

- [X] T014 [US2] Tests in `testes/visao/test_parry_visao.gd`: blue on exactly while `aparando()`, pose different from the defense, reaction on the first frame, everything back to normal afterwards, defense without blue. See them fail
- [X] T015 [US2] Energy and poses in `jogo/visao/lutador_visao.gd` and `jogo/visao/poses.gd`, without changing any shader text
- [X] T016 [P] [US2] Defense in cream, orange chips and ring of the parry in `jogo/visao/efeitos/impacto.gd` and `jogo/visao/luta_visao.gd`
- [X] T017 [P] [US2] Two sounds at the end of `ferramentas/gerar_sons.py`, into `arte/sons/`, and `jogo/visao/som_luta.gd`; origin in `docs/CREDITOS.md`; `testes/visao/test_sons.gd` passing
- [X] T018 [US3] Orange trail of the chip on the life bar in `jogo/visao/painel.gd`, tested in `testes/visao/test_painel.gd`
- [X] T019 [US2] New mode `parry` in `ferramentas/fotografar.gd`; pictures of the twelve, defense and parry, and a sequence of one attempt, to `docs/capturas/010/`

## Phase 7: User Story 5 - Know the new controls (P3)

- [X] T020 [US5] Hints of contracts/controls.md in `jogo/visao/painel.gd` and special still shown as F, tested in `testes/visao/test_painel.gd`; does not cover the power buttons
- [X] T021 [P] [US5] Parry in the rehearsal of `jogo/telas/preparo.gd` and in `ferramentas/medir_quadros.gd`; look for any other text that mentions G or the old parry

## Phase 8: Measure and tune

- [X] T022 Whole suite with `aprendizado/scripts/suite.sh`; `ferramentas/bagunca.gd` and `ferramentas/bagunca_tela.gd` without errors
- [X] T023 Tournament at medium and hard (SC-005, SC-006) and a fighter that only defends (SC-007); adjust only values in `dados/`; written in `specs/010-parry-rework/medidas.md`
- [X] T024 Walk with four fighters and reaction time (SC-008), in `specs/010-parry-rework/medidas.md`
- [X] T025 Record the fights again with `ferramentas/gravar_partidas.gd` and run the whole suite once more

## Phase 9: Polish

- [X] T026 New lessons in `aprendizado/`; `specs/002-parry/spec.md` points to this one; list of rewritten tests in `specs/010-parry-rework/medidas.md`
- [X] T027 **User**: practice, 5 fights and an answer about the parry and the chip damage (SC-002, SC-003, SC-009). Commit and push only with their ok

## Dependencies

- T003 and T004 before everything. US1 before US4 and US2. US3 needs only T003, T004 and T007 (same file).
- T018 needs T011. T019 needs T014 to T016. Phase 8 needs all stories.
- T025 only after the last value changes.

## Parallel examples

- After T015: T016 (effects) and T017 (sounds) touch different files.
- T021 together with T020.
- In T023 each tournament already runs in several processes; one level at a time, on a copy.

## Implementation strategy

MVP: phases 1 to 3 give a parry that works against the dummy. Since the user prefers to test everything at once, the delivery is the whole feature after phase 9, with no
stop in the middle.
