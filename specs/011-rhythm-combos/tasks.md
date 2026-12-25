# Tasks: Combos by order and rhythm

**Input**: Design documents from `specs/011-rhythm-combos/`

**Prerequisites**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md), [data-model.md](data-model.md), [contracts/commands.md](contracts/commands.md)

**Tests**: mandatory (Constitution II). Each test is seen failing for the right reason before the code.

**Format**: `[ID] [P?] [Story] Description`. [P] = can run together with its neighbors.

**Two deliveries**: phases 1 to 8 are the system with Sombra and Arsenal. **Phase 9 only starts after the user plays and approves.**

# Delivery 1: the system, Sombra and Arsenal

## Phase 1: Setup

- [X] T001 Read `aprendizado/regras-e-codigo.md`, `equilibrio.md`, `animacao-e-efeitos.md`, `sons.md`, `testes.md`, `desempenho.md`, `estilo.md` and `ferramentas.md`
- [X] T002 Keep a copy of the game as it is with `aprendizado/scripts/copiar.sh` and write the before in `specs/011-rhythm-combos/medidas.md`: opening, entering a fight, frames with four, response, average round and wins of the twelve at medium and hard

## Phase 2: Foundational

**Purpose**: the list, the tree and the state, with the twelve fighting exactly as today.

- [X] T003 Tests in `testes/regras/test_arvore_combos.gd`: reading the grammar of contracts/commands.md and refusing wrong text; nodes, `tem_pausa` and `fim` of a test list; a command that begins another; a fighter without a list gets the tree of today. Validation cases in `testes/regras/test_dados.gd`, which also starts reading `dados/golpes/combos/`. See them fail
- [X] T004 Create `jogo/regras/dados/dados_combo.gd` with the rules of data-model.md for `DadosCombo.titulo`, `DadosCombo.comando`, `DadosCombo.golpe` and `DadosCombo.papel`
- [X] T005 [P] Create `jogo/regras/dados/dados_assinatura.gd` with the rules of data-model.md for `DadosAssinatura.nome`, `DadosAssinatura.arma`, `DadosAssinatura.lugar`, `DadosAssinatura.puxa`, `DadosAssinatura.recarga`, `DadosAssinatura.corpo_a_corpo`, `DadosAssinatura.preparo` and `DadosAssinatura.aparavel`
- [X] T006 Add to `jogo/regras/dados/dados_lutador.gd` the fields and rules of data-model.md for `DadosLutador.combos`, `DadosLutador.jeito`, `DadosLutador.leves`, `DadosLutador.leve_ritmo`, `DadosLutador.pesado_abre`, `DadosLutador.pesado_meio`, `DadosLutador.aereo_2` and `DadosLutador.aereo_3`, including `DadosAssinatura.arremesso` and `DadosAssinatura.atordoamento` of data-model.md when a command begins another
- [X] T007 Create `jogo/regras/arvore_combos.gd` (nodes of `ArvoreCombos` in data-model.md, place of each common attack by research R4) and `DadosLutador.arvore()`
- [X] T008 Replace `indice_leve` and `proximo_leve` by `Lutador.combo_no`, `Lutador.combo_espera` and `Lutador.combo_em` of data-model.md in `jogo/regras/lutador.gd` (also in `resumo()`), `partida.gd`, `combate.gd` and `jogo/bot/bot.gd`; adapt `testes/regras/test_combo.gd`
- [X] T009 Proof that nothing changed: `testes/regras/test_partidas_gravadas.gd` identical without recording again, and the whole suite with `aprendizado/scripts/suite.sh`

**Checkpoint**: same game as before on a new base.

## Phase 3: User Story 1 - The rhythm changes the attack (P1)

**Goal**: pressing at once or after the pause gives different attacks, with a signal of when the pause starts.

**Independent Test**: `testes/regras/test_combos.gd`, with a test fighter, each command at the start, middle and end of each time.

- [X] T010 [US1] Tests in `testes/regras/test_combos.gd`: slack, start and end of the pause; press kept during the attack; after a hit and after a miss; freeze does not count; hold in the first half and release in the second; dash, power or walking away releases at the usual time; jump, parry, defense, taunt, being hit, new round and slow motion end the combo; two equal fighters; four fighters. See them fail
- [X] T011 [US1] Add `DadosGerais.ritmo_folga`, `DadosGerais.ritmo_pausa` and `DadosGerais.ar_sustenta` of data-model.md to `jogo/regras/dados/dados_gerais.gd`, `dados/geral.tres` and `testes/apoio/ajuda.gd`, and `RITMO_ABRIU` at the end of `jogo/regras/evento.gd`
- [X] T012 [US1] Create `jogo/regras/combos.gd` (`pedir`, `esperando`, `contar`, `largar` of contracts/commands.md) with the transitions of data-model.md, and use it in `jogo/regras/combate.gd` and `jogo/regras/movimento.gd`
- [X] T013 [US1] Tests in `testes/visao/test_ritmo_visao.gd`: flash of 0.1 s only with `RITMO_ABRIU` of the player's fighter, never blue, off afterwards, and does not hide the light of the parry. See them fail
- [X] T014 [US1] Flash in `jogo/visao/lutador_visao.gd` and `jogo/visao/luta_visao.gd` without changing shader text; click at the end of `ferramentas/gerar_sons.py`, into `arte/sons/`, and in `jogo/visao/som_luta.gd`; origin in `docs/CREDITOS.md`

**Checkpoint**: the rhythm works with a test fighter.

## Phase 4: User Story 2 - The order changes the attack (P1)

**Goal**: heavy in the middle of a combo gives what the list says; up, air and down work.

**Independent Test**: heavy alone, L H H, L L H, H `...` H and H L give five different attacks.

- [X] T015 [US2] Tests in `testes/regras/test_combos_ordem.gd`: the five attacks above; every sequence of up to 6 presses gives an attack (contract, promise 2); outside the list starts again; canceling always ends (promise 3); a hit can be canceled by dash, jump, power and special. See them fail
- [X] T016 [US2] Implement the press outside the list and the cancel rules in `jogo/regras/combos.gd` and `jogo/regras/combate.gd` (research R5)
- [X] T017 [US2] Tests in `testes/regras/test_combos_ar.gd`: up and jump after; both held by a hit in the air and nobody held by a miss; reduced gravity in the pause; down pulls both; landing ends the combo; never beyond 15 hits and 150 steps; low ceiling and gap of a map. See them fail
- [X] T018 [US2] Implement holding and falling together in `jogo/regras/movimento.gd` and `jogo/regras/combate.gd` (research R7)
- [X] T019 [US2] Tests in `testes/regras/test_assinatura.gd`: each value of `DadosAssinatura.lugar`, several hits counting as one, each enemy hit once in a fight of four, breakable objects, attack that advances does not go into a gap, limit of the combo also cuts signature attacks. See them fail
- [X] T020 [US2] Implement places and several hits in `jogo/regras/combate.gd`; check the 39 places that ask for `DadosPoder` in `jogo/` and write the decision of each one in `specs/011-rhythm-combos/medidas.md`
- [X] T021 [US2] Create the common places `leve_5`, `leve_ritmo`, `pesado_abre`, `pesado_meio`, `aereo_2` and `aereo_3` in `dados/golpes/` with the starting values of data-model.md

**Checkpoint**: the whole system works with test fighters. Only data and looks are missing.

## Phase 5: User Story 3 - Commands and fantasy, Sombra and Arsenal (P1)

**Goal**: the two examples of the user, complete.

**Independent Test**: `ferramentas/experimentar.gd` with each one; pictures of the 14 attacks without the panel.

- [X] T022 [US3] Tests over the real data in `testes/regras/test_combos_dados.gd`, for every fighter that has a list: each command comes out in 100% of the tries at the edges of each time (SC-001), first half connects, at most three equal commands between two fighters, damage with a pause 15% to 40% higher (FR-008), at most 35% of the smallest life (SC-006), 0.13 s of warning (FR-010). See them fail
- [X] T023 [US3] Tests in `testes/visao/test_assinaturas_visao.gd`, for every fighter that has a list: movement, effect and sound exist and belong to nobody else; hits where the rule says; weapon goes back and energy goes out at the end, when interrupted, at the end of the round and in the next fight, in the four places. See them fail
- [X] T024 [US3] Move the poses of each fighter to `jogo/visao/poses/`, one file each, keeping `jogo/visao/poses.gd` as the entry; `testes/visao/test_corpo_ossos.gd` still passing with no pose changed
- [X] T025 [P] [US3] Sombra, data: seven attacks in `dados/golpes/combos/apostador/` and list, places and line in `dados/lutadores/apostador.tres`, from spec.md and data-model.md
- [X] T026 [P] [US3] Arsenal, data: the same in `dados/golpes/combos/arsenal/` and `dados/lutadores/arsenal.tres`; `DadosAssinatura.arma` of data-model.md counting for the passive in `jogo/regras/poderes/arsenal.gd`, tested in `testes/regras/test_arsenal.gd`
- [X] T027 [P] [US3] Sombra, movement: own common attacks and seven signature ones in `jogo/visao/poses/apostador.gd`, seen with `aprendizado/scripts/ver_pose.sh`
- [X] T028 [US3] Sombra, effects in `jogo/visao/efeitos/apostador/`: shadow that repeats, dark fist, hand from the floor, giant arm, cards as blades
- [X] T029 [P] [US3] Arsenal, movement: own common attacks and seven signature ones in `jogo/visao/poses/arsenal.gd`
- [X] T030 [US3] Arsenal, effects in `jogo/visao/efeitos/arsenal/`: weapon of each attack leaves her back and returns; wrench and pistols as small new objects, by script in `arte/modelos/lutadores/`, origin in `docs/CREDITOS.md`
- [X] T031 [US3] 14 sounds at the end of `ferramentas/gerar_sons.py`, into `arte/sons/`, and in `jogo/visao/som_luta.gd` by the name in `GOLPE_INICIOU`; old ones identical; `testes/visao/test_sons.gd` passing; origin in `docs/CREDITOS.md`
- [X] T032 [US3] New mode `combos` in `ferramentas/fotografar.gd`; pictures of the 14 attacks, alone and beside the powers of the same fighter, to `docs/capturas/011/`; look at each one: whose is it, both bodies visible, not a copy of a power (FR-006); fix what fails

**Checkpoint**: Sombra and Arsenal playable with their lists.

## Phase 6: User Story 4 - Fighting against it (P2)

**Goal**: defense, parry and bots answer the new combos.

**Independent Test**: defend and parry each combo of the two fighters; matches between bots at the three levels.

- [X] T033 [US4] Tests in `testes/regras/test_defesa.gd` and `testes/regras/test_parry.gd`: signature attack takes 30% through the defense and common ones 0 (FR-011); parry works on all, except on the floor or holding; the defense holds the whole combo. See them fail and fix in `jogo/regras/combate.gd`
- [X] T034 [US4] Tests in `testes/bot/test_bot_combos.gd`: easy only light alone, medium without a pause, hard the whole list; the bot presses inside each time; hard with 40% of the damage of common attacks outside the light command (SC-008); hard answers the second half of the pause; same seed, same fight. See them fail
- [X] T035 [US4] Create `jogo/bot/bot_combos.gd` and use it in `jogo/bot/bot.gd`; `DadosBot.repertorio`, `DadosBot.le_pausa` and `DadosBot.combo` of data-model.md in `jogo/bot/dados_bot.gd` and `dados/bot/*.tres`

## Phase 7: User Story 5 - Finding out the combos (P2)

**Goal**: the commands of the player's fighter are one button away.

**Independent Test**: open the pause, read the list and do the seven in training.

- [X] T036 [US5] Tests in `testes/telas/test_lista_combos.gd`: seven lines equal to the data, buttons of keyboard, mouse and controller, pause drawn, marks, opens and closes with keyboard and controller, fits in 1080p, fighter without a list shows the commands of today, all in Portuguese (`testes/telas/test_idioma.gd`). See them fail
- [X] T037 [US5] Create `jogo/telas/lista_combos.gd` and the COMBOS button in `jogo/telas/menu_luta.gd` and `jogo/visao/luta_visao.gd`, following "List on the screen" of contracts/commands.md
- [X] T038 [P] [US5] Line `DadosLutador.jeito` of data-model.md in `jogo/telas/ficha_lutador.gd`, tested in `testes/telas/test_escolha.gd`; write the line of all twelve in `dados/lutadores/*.tres` only when each one gets a list
- [X] T039 [US5] Picture of the list and of the card with `ferramentas/capturar_telas.gd`, to `docs/capturas/011/`

## Phase 8: Measure and deliver the first part

- [X] T040 Rehearse the signature attacks in `jogo/telas/preparo.gd`, both fighters of the pair at once, tested in `testes/telas/test_preparo.gd`
- [X] T041 COMBOS and one combo with a pause in `ferramentas/percorrer.gd`; lights, heavies and pauses in `ferramentas/bagunca.gd` and `ferramentas/bagunca_tela.gd`; run the three without errors
- [X] T042 Measure opening, entering a fight, four fighters doing combos and response (SC-004, SC-007) against the before, in `specs/011-rhythm-combos/medidas.md`; fix what goes beyond
- [X] T043 Tournament of Sombra and Arsenal against all, medium and hard, on a copy; adjust only values of the two in `dados/`; round between 30 and 75 s; in `specs/011-rhythm-combos/medidas.md`
- [X] T044 Record the fights again with `ferramentas/gravar_partidas.gd`, whole suite with `aprendizado/scripts/suite.sh`, and new lessons in `aprendizado/`
- [X] T045 **User**: plays with Sombra and Arsenal and says if the rhythm is good (SC-002, first half of SC-009); adjust `DadosGerais.ritmo_folga` and `DadosGerais.ritmo_pausa` in `dados/geral.tres` if asked. Commit and push only with their ok

**STOP**: nothing below starts before the ok of T045.

# Delivery 2: the other ten

## Phase 9: User Story 3 - Commands and fantasy, the other ten (P1)

**Goal**: the same quality for all, in three groups. The tests of phase 5 already cover each fighter as soon as the list exists, and they must be seen failing first.

**Independent Test**: the same of phase 5, for each fighter.

For every fighter below, **data** = seven attacks in `dados/golpes/combos/<id>/` plus list, places and line in `dados/lutadores/<id>.tres`, from spec.md and the roles of data-model.md; **look** = common and signature movements in `jogo/visao/poses/<id>.gd` and effects in `jogo/visao/efeitos/<id>/`.

### Group A, heavy

- [X] T046 [P] [US3] Ronin, data in `dados/golpes/combos/ronin/` and `dados/lutadores/ronin.tres`; the edge of the parry goes to the next hit, signature or not (`testes/regras/test_ronin.gd`)
- [X] T047 [P] [US3] Campeã, data in `dados/golpes/combos/campea/` and `dados/lutadores/campea.tres`; `H H` holds and does not throw; the throw over the shoulder goes behind her and counts for the audience (`testes/regras/test_campea.gd`)
- [X] T048 [P] [US3] Sucateiro, data in `dados/golpes/combos/sucateiro/` and `dados/lutadores/sucateiro.tres`; `H H` holds and does not throw; magnet pulls with the arrasto he already has (`testes/regras/test_sucateiro.gd`)
- [X] T049 [P] [US3] Ronin, look in `jogo/visao/poses/ronin.gd` and `jogo/visao/efeitos/ronin/`; sword leaves and returns to the sheath
- [X] T050 [P] [US3] Campeã, look in `jogo/visao/poses/campea.gd` and `jogo/visao/efeitos/campea/`; audience shouts on the slap
- [X] T051 [P] [US3] Sucateiro, look in `jogo/visao/poses/sucateiro.gd` and `jogo/visao/efeitos/sucateiro/`; car engine and crane hook as small new objects, by script in `arte/modelos/lutadores/`
- [X] T052 [US3] 21 sounds of the group at the end of `ferramentas/gerar_sons.py`, into `arte/sons/` and `jogo/visao/som_luta.gd`; origin of sounds and objects in `docs/CREDITOS.md`
- [X] T053 [US3] Pictures of the group to `docs/capturas/011/` and looked at one by one, suite, and quick tournament (60 fights per pair) of the three; big deviations fixed in `dados/`

### Group B, powers of the body

- [X] T054 [P] [US3] Elementalista, data in `dados/golpes/combos/elementos/` and `dados/lutadores/elementos.tres`; each command with one element
- [X] T055 [P] [US3] Tinta, data in `dados/golpes/combos/tinta/` and `dados/lutadores/tinta.tres`; `L H L` holds and does not throw; marks and puddles inside the limit of 40 (`testes/regras/test_tinta.gd`)
- [X] T056 [P] [US3] Invocadora, data in `dados/golpes/combos/invocadora/` and `dados/lutadores/invocadora.tres`; beasts of a combo do not count as a summoned one nor for the passive (`testes/regras/test_invocadora.gd`)
- [X] T057 [P] [US3] Elementalista, look in `jogo/visao/poses/elementos.gd` and `jogo/visao/efeitos/elementos/`; fire, water, stone and air already in his kit, smaller than in the powers
- [X] T058 [P] [US3] Tinta, look in `jogo/visao/poses/tinta.gd` and `jogo/visao/efeitos/tinta/`; hand of paint grows and returns to its size
- [X] T059 [P] [US3] Invocadora, look in `jogo/visao/poses/invocadora.gd` and `jogo/visao/efeitos/invocadora/`; only parts of the animals, coming out of her body
- [X] T060 [US3] 21 sounds of the group at the end of `ferramentas/gerar_sons.py`, into `arte/sons/` and `jogo/visao/som_luta.gd`; origin of sounds and objects in `docs/CREDITOS.md`
- [X] T061 [US3] Pictures of the group to `docs/capturas/011/` and looked at one by one, suite, and quick tournament (60 fights per pair) of the three; big deviations fixed in `dados/`

### Group C, rhythm and speed

- [X] T062 [P] [US3] DJ, data in `dados/golpes/combos/dj/` and `dados/lutadores/dj.tres`; combo and beat of the passive at the same time (`testes/regras/test_dj.gd`)
- [X] T063 [P] [US3] Entregadora, data in `dados/golpes/combos/entregadora/` and `dados/lutadores/entregadora.tres`; embalo never shortens the warning below 0.13 s (`testes/regras/test_entregadora.gd`)
- [X] T064 [P] [US3] Médica, data in `dados/golpes/combos/medica/` and `dados/lutadores/medica.tres`; poison inside the limit that exists (`testes/regras/test_medica.gd`)
- [X] T065 [P] [US3] Capoeirista, data in `dados/golpes/combos/capoeirista/` and `dados/lutadores/capoeirista.tres`; signature attacks count as different for the ginga (`testes/regras/test_capoeirista.gd`)
- [X] T066 [P] [US3] DJ, look in `jogo/visao/poses/dj.gd` and `jogo/visao/efeitos/dj/`; ring of sound with the shader that exists
- [X] T067 [P] [US3] Entregadora, look in `jogo/visao/poses/entregadora.gd` and `jogo/visao/efeitos/entregadora/`; trail of light and delivery bag
- [X] T068 [P] [US3] Médica, look in `jogo/visao/poses/medica.gd` and `jogo/visao/efeitos/medica/`; scalpel, syringe and gas
- [X] T069 [P] [US3] Capoeirista, look in `jogo/visao/poses/capoeirista.gd` and `jogo/visao/efeitos/capoeirista/`; kicks with the arcs that exist
- [X] T070 [US3] 28 sounds of the group at the end of `ferramentas/gerar_sons.py`, into `arte/sons/` and `jogo/visao/som_luta.gd`; origin of sounds and objects in `docs/CREDITOS.md`
- [X] T071 [US3] Pictures of the group to `docs/capturas/011/` and looked at one by one, suite, and quick tournament (60 fights per pair) of the four; big deviations fixed in `dados/`

**Checkpoint**: the twelve have their lists.

## Phase 10: Measure and polish

- [X] T072 Full tournament, medium and hard, 100 fights per pair and 300 for doubtful pairs, on a copy (SC-005, SC-006); adjust values in `dados/` little by little; in `specs/011-rhythm-combos/medidas.md`
- [X] T073 Fights of four with `ferramentas/torneio_grupo.sh`; frames, response, opening and entering a fight (SC-004, SC-007), in `specs/011-rhythm-combos/medidas.md`
- [X] T074 `ferramentas/bagunca.gd`, `bagunca_tela.gd`, `maratona.gd` and `percorrer.gd` with the twelve, without errors
- [X] T075 Record the fights again with `ferramentas/gravar_partidas.gd` after the last value, and whole suite with `aprendizado/scripts/suite.sh`
- [X] T076 New lessons in `aprendizado/`, with the steps for combos in `aprendizado/lutador-novo.md`; checklist of what was and was not verified in `specs/011-rhythm-combos/medidas.md`
- [ ] T077 **User**: plays with the twelve, says whose each attack is and if it is good (SC-003, SC-009, SC-010); answers in `specs/011-rhythm-combos/medidas.md`. Commit and push only with their ok

## Requirements and tasks

| Requirement | Tasks |
|---|---|
| FR-001, FR-002 rhythm and order | T010, T012, T015 |
| FR-003 signal of the pause | T014 and its test |
| FR-004, FR-005 commands and attacks of their own | T006, T022, T023, phases 5 and 9 |
| FR-006 not a copy of a power | T032 and the pictures of each group |
| FR-007 the rest stays | T009, T021 |
| FR-008, FR-010 damage and warning | T022 |
| FR-009, FR-017 limits | T017, T018, T019, T020 |
| FR-011 defense | T033 |
| FR-012 no press ignored | T015, T016 |
| FR-013 bots | T034, T035 |
| FR-014 list and line | T036, T037, T038 |
| FR-015 own movements for the first attacks | movement of Sombra and Arsenal in phase 5; look of Elementalista, Tinta, Invocadora and DJ in phase 9 |
| FR-016 no rank of style | nothing to do: left out |

## Dependencies

- Phase 2 before everything; T009 proves the base before any new behavior.
- US1 → US2 (same files). US2 → US3, US4 and US5. US4 and US5 use the lists of Sombra and Arsenal, from phase 5.
- In phase 5: tests and the split of the poses first; then the two fighters; sounds and pictures at the end.
- Phase 8 needs all stories. **Phase 9 needs T045.** The groups go one after the other, and inside a group each look needs the data of its fighter.
- Recording fights again only after the last value of each delivery.

## Parallel examples

- `dados_combo.gd` and `dados_assinatura.gd` are separate files.
- Phase 5: data of Sombra and of Arsenal; later, movement of each one.
- Phase 9: the fighters of a group do not share files. Sounds do, so they come together in a single task.
- Test suites and tournaments already run in several processes; one tournament at a time, on a copy.

## Implementation strategy

The smallest useful piece is US1 with a test fighter, but it only shows its value with real attacks. So the first thing the user plays is delivery 1: the system, Sombra, Arsenal,
bots and list. If the rhythm is not good there, it costs two numbers or 14 attacks, not 84. Delivery 2 repeats a path already approved.
