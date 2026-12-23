# Tasks: O Apostador

**Input**: Design documents from `/specs/003-apostador/`

**Prerequisites**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md), [data-model.md](data-model.md),
[contracts/](contracts/), [quickstart.md](quickstart.md)

**Tests**: required by the constitution (Principle II). Write the test, see it fail for the right reason, then the code.

**Organization**: one phase per user story. A phase only starts after the **GATE** of the previous one (Principle V).

## Format: `[ID] [P?] [Story] Description`

- **[P]**: can run in parallel (different files, no unfinished dependency)
- Starting values of every balance file are in [contracts/dados.md](contracts/dados.md)
- Test file names must be unique in the whole project
- Commits, only with the user's ok, are asked for at each gate

---

## Phase 1: Setup

**Purpose**: prove later that the other fighters did not change, and be able to open a fight with him

- [X] T001 Let ferramentas/torneio.sh also save the sorted raw match lines to a file given by the caller, without changing its current output
- [X] T002 Before any edit in jogo/, record 300 fights for each of the 3 old pairs in specs/003-apostador/base/torneio.txt; run it twice and confirm both are identical
- [X] T003 [P] Create ferramentas/experimentar.gd, which opens jogo/telas/luta.tscn with the two fighters given on the command line, player against bot

---

## Phase 2: Foundational

**Purpose**: the fighter exists as data and has a place for his visuals. Blocks every story

- [X] T004 Create dados/lutadores/apostador.tres with name, two colors, 2 jumps and the shared basic hits; keep `treino` on until the kit is complete (T053), so testes/regras/test_dados.gd stays valid
- [X] T005 Create the empty kit visual with the shared shadow palette (near-black, violet rim, white numbers) in jogo/visao/efeitos/apostador/apostador_visao.gd and register it in jogo/visao/efeitos/efeitos_poder.gd

**Checkpoint**: `ferramentas/experimentar.gd` opens a fight with him using basic hits; suite passes

---

## Phase 3: User Story 1 - Move with the chain (Priority: P1) 🎯 MVP

**Goal**: third jump throws a chain that pulls him up or along the dash

**Independent Test**: cross the arena and escape a corner with only jumps, dash and chain

### Tests for User Story 1

- [X] T006 [P] [US1] Failing tests in testes/regras/test_corrente.gd: up without dash; 8 dash directions; dash without stick; window edges at 15 and 16 steps after the dash; dash cut short by an attack; dash before the second jump ignored; no dash charge left (SC-002, FR-001, FR-002)
- [X] T007 [US1] Failing tests in testes/regras/test_corrente.gd: one use per airtime, recovered on landing and at round start; farther than a dash; no damage, no immunity, does not push the opponent, does not spend dash; hit ends it; attack or power right after it; wall and ceiling; other fighters never enter the state; same seed gives the same `resumo()` (FR-003, FR-004)
- [X] T008 [P] [US1] Failing test in testes/regras/test_dados.gd for the chain checks of contracts/dados.md

### Implementation for User Story 1

- [X] T009 [P] [US1] Create jogo/regras/dados/dados_corrente.gd with data-model.md `DadosCorrente.passos_cima`, `DadosCorrente.velocidade_cima`, `DadosCorrente.saida_cima`, `DadosCorrente.passos_lado`, `DadosCorrente.velocidade_lado` and `DadosCorrente.janela`
- [X] T010 [US1] Add data-model.md `DadosLutador.corrente` in jogo/regras/dados/dados_lutador.gd and fill it in dados/lutadores/apostador.tres with passive `corrente`
- [X] T011 [US1] Append state `PUXADO` and add data-model.md `Lutador.corrente_usada`, `Lutador.rumo_corrente` and `Lutador.janela_corrente`, included in `resumo()`, in jogo/regras/lutador.gd; append event `CORRENTE` in jogo/regras/evento.gd
- [X] T012 [US1] Implement aim window, permission, start and end of the pull in jogo/regras/corrente.gd and call it from jogo/regras/combate.gd, jogo/regras/movimento.gd, jogo/regras/arena.gd and jogo/regras/partida.gd until T006 to T008 pass
- [X] T013 [P] [US1] Draw the chain, from the hand to the point it pulls to, in jogo/visao/efeitos/apostador/corrente_visao.gd and its reaction in jogo/visao/efeitos/apostador/apostador_visao.gd
- [X] T014 [P] [US1] Create the two pull poses in jogo/visao/poses.gd and use them in jogo/visao/lutador_visao.gd
- [X] T015 [P] [US1] Generate the chain sound in ferramentas/gerar_sons.py and play it in jogo/visao/som_luta.gd
- [X] T016 [US1] Run the full suite, compare the tournament with specs/003-apostador/base/torneio.txt (must be identical), capture both pulls in docs/capturas/apostador/ with ferramentas/capturar.gd and check the camera follows them
- [X] T017 [US1] **GATE**: the user plays quickstart stage 1 and approves the movement; note it in specs/003-apostador/medicoes.md

**Checkpoint**: he moves like nobody else, with no power yet

---

## Phase 4: User Story 2 - Fight at range (Priority: P2)

**Goal**: a fan of 3 exploding cards and a wide shadow slash

**Independent Test**: beat the easy bot with only basic hits, cards and slash

### Tests for User Story 2

- [X] T018 [P] [US2] Failing tests in testes/regras/test_apostador.gd for cards: 3 in a fan, aimed at the opponent's height, one combo hit in total, each one parryable and returned with the same damage, chain from a basic hit, cooldown (FR-005)
- [X] T019 [US2] Failing tests in testes/regras/test_apostador.gd for the slash: level along the facing direction, faster than cards, wide only across its flight, one hit per use, parryable and returned, chains from a basic hit (FR-006)

### Implementation for User Story 2

- [X] T020 [US2] Add data-model.md `DadosPoder.meia_largura` in jogo/regras/dados/dados_poder.gd and use it in the projectile hit of jogo/regras/poderes/efeitos.gd; 0 keeps today's result
- [X] T021 [US2] Create dados/golpes/cartas.tres and dados/golpes/corte.tres and add them to dados/lutadores/apostador.tres
- [X] T022 [US2] Implement both powers as KitApostador in jogo/regras/poderes/apostador.gd and call it from jogo/regras/poderes/poder.gd until T018 and T019 pass
- [X] T023 [P] [US2] Create the card and its shadow burst on contact in jogo/visao/efeitos/apostador/carta.gd
- [X] T024 [P] [US2] Create the wide blade, drawn as wide as it hits, in jogo/visao/efeitos/apostador/corte.gd
- [X] T025 [US2] Register both, with enough ready copies, in jogo/visao/efeitos/efeitos_poder.gd; add icons in jogo/visao/icones.gd and throw poses with a readable warning in jogo/visao/poses.gd (FR-010)
- [X] T026 [P] [US2] Generate card, burst and slash sounds in ferramentas/gerar_sons.py and play them in jogo/visao/som_luta.gd
- [X] T027 [US2] Run the full suite, compare the tournament with specs/003-apostador/base/torneio.txt, capture both powers and their parries in docs/capturas/apostador/
- [X] T028 [US2] **GATE**: the user plays quickstart stage 2 and approves; note it in specs/003-apostador/medicoes.md

**Checkpoint**: reliable kit working without any luck

---

## Phase 5: User Story 3 - Roll the dice (Priority: P2)

**Goal**: up to 3 stored dice, thrown one per press, six results

**Independent Test**: roll against the training dummy and see and recognise every result

### Tests for User Story 3

- [X] T029 [P] [US3] Failing tests in testes/regras/test_dados_sombra.gd for storage and throw: starts each round with 3; one per press; three presses 6 or more steps apart all come out; denied at 0; recovers one at a time; powers with 1 charge behave as before (FR-019)
- [X] T030 [US3] Failing tests in testes/regras/test_dados_sombra.gd for the die: flies, bounces and stops inside the arena, wall included; blocks nothing; survives its owner being hit; shows the number at least 24 steps before acting; 6,000 rolls within 15% to 18.5%; same seed gives the same rolls; removed when the round ends (SC-003, FR-007, FR-009, FR-018)
- [X] T031 [US3] Failing tests in testes/regras/test_dados_sombra.gd for results 1, 2 and 3: thrown away and open without damage, ending attack, dash or pull; no effect while stunned, thrown, getting up, open or in a special; speed renews and does not add; heal stops at the life he started the round with, tie-break included, and never revives (FR-008)
- [X] T032 [US3] Failing tests in testes/regras/test_dados_sombra.gd for results 4 and 5: full circle of parryable cards counting as one combo hit; explosion where the opponent was, avoided by walking after the warning, not parryable; equal numbers each happen (FR-020)
- [X] T033 [P] [US3] Failing tests in testes/regras/test_buraco_negro.gd for result 6: harmless while opening; pulls only the opponent; escaped with one dash from the touching edge; first touch hits once and closes it; not parryable; nearest of two acts; ignores who is dashing, pulled, getting up, submerged or in a special; nobody leaves the arena (FR-021)
- [X] T034 [P] [US3] Failing tests in testes/regras/test_dados.gd for the dice and hole checks of contracts/dados.md

### Implementation for User Story 3

- [X] T035 [US3] Add data-model.md `DadosPoder.cargas` in jogo/regras/dados/dados_poder.gd and `Lutador.guardados` in jogo/regras/lutador.gd, included in `resumo()`; use them in jogo/regras/poderes/poder.gd, jogo/regras/combate.gd and jogo/regras/partida.gd until T029 passes
- [X] T036 [P] [US3] Create jogo/regras/dados/dados_dado.gd with data-model.md `DadosDado.quique`, `DadosDado.atrito`, `DadosDado.passos_rolando`, `DadosDado.passos_mostrando`, `DadosDado.azar_recuo`, `DadosDado.azar_salto`, `DadosDado.azar_passos`, `DadosDado.pressa_fator`, `DadosDado.pressa_passos`, `DadosDado.cura`, `DadosDado.leque`, `DadosDado.explosao` and `DadosDado.buraco`
- [X] T037 [US3] Create dado, leque_dado, explosao_sombra and buraco_negro in dados/golpes/ and put `dado` first among the powers of dados/lutadores/apostador.tres
- [X] T038 [US3] Append the types of data-model.md `Efeito.tipo` (`DADO`, `EXPLOSAO`, `BURACO`) and add `Efeito.numero`, included in `resumo()`, in jogo/regras/efeito.gd; append `DADO_PAROU` and `DADO_RESOLVEU` in jogo/regras/evento.gd
- [X] T039 [US3] Implement throw, bounce, stop, number and end of round in jogo/regras/poderes/apostador.gd, jogo/regras/poderes/efeitos.gd and jogo/regras/partida.gd until T030 passes
- [X] T040 [US3] Add data-model.md `Lutador.pressa`, `Lutador.pressa_fator` and `Lutador.vida_maxima`, included in `resumo()`, in jogo/regras/lutador.gd and implement results 1, 2 and 3 in jogo/regras/poderes/apostador.gd and jogo/regras/movimento.gd until T031 passes
- [X] T041 [US3] Implement results 4 and 5 in jogo/regras/poderes/apostador.gd and jogo/regras/poderes/efeitos.gd until T032 passes
- [X] T042 [US3] Implement result 6, with the pull before the arena limits, in jogo/regras/poderes/apostador.gd and jogo/regras/movimento.gd until T033 and T034 pass
- [X] T043 [P] [US3] Create the die, rolling to the right face, and its big number visible from both sides after `DADO_PAROU`, in jogo/visao/efeitos/apostador/dado.gd
- [X] T044 [P] [US3] Create the explosion with its warning on the ground in jogo/visao/efeitos/apostador/explosao_sombra.gd and the black hole, with its reach visible, in jogo/visao/efeitos/apostador/buraco_negro.gd
- [X] T045 [US3] Register them, with ready copies for six results at once, in jogo/visao/efeitos/efeitos_poder.gd; show bad luck, speed and heal on the body in jogo/visao/efeitos/apostador/apostador_visao.gd; add the throw pose in jogo/visao/poses.gd
- [X] T046 [US3] Failing test for the count of stored dice in testes/visao/test_painel.gd, then show it with the time of the next one in jogo/visao/painel.gd and the icon in jogo/visao/icones.gd
- [X] T047 [P] [US3] Generate roll, stop, black hole and result sounds in ferramentas/gerar_sons.py and play them in jogo/visao/som_luta.gd
- [X] T048 [US3] Run the full suite, compare the tournament with specs/003-apostador/base/torneio.txt, capture the six results in docs/capturas/apostador/ and check every number and warning reads against the arena (FR-022)
- [X] T049 [US3] **GATE**: the user plays quickstart stage 3 and approves; note it in specs/003-apostador/medicoes.md

**Checkpoint**: the gambler gambles

---

## Phase 6: User Story 4 - Steal the ult (Priority: P3)

**Goal**: the special performs the opponent's special against its owner

**Independent Test**: use it against each fighter and check that theirs comes out

### Tests for User Story 4

- [X] T050 [P] [US4] Failing tests in testes/regras/test_roubo.gd: for every fighter in `Escolha.LUTADORES`, stolen damage, reach and warning equal the original; full bar spent; opponent loses half once, when the gesture ends, from 0, 50 and 100; round ending during the gesture keeps the charge; both specials on the same step; dummy without special denies without spending (SC-004, FR-011, FR-012, FR-013)
- [X] T051 [US4] Failing tests in testes/regras/test_roubo.gd: stolen paint explosion uses anyone's paint, while Tinta against Tinta still uses only its own; Apostador against Apostador takes half and throws six independent dice, spread out, without spending stored ones (FR-023)

### Implementation for User Story 4

- [X] T052 [US4] Create dados/golpes/roubo.tres and implement gesture, charge loss, stolen special and the six dice in jogo/regras/poderes/especial.gd and jogo/regras/poderes/apostador.gd, with the paint owner rule in jogo/regras/poderes/tinta.gd, until T050 and T051 pass
- [X] T053 [US4] Set the special and turn `treino` off in dados/lutadores/apostador.tres; testes/regras/test_dados.gd now demands the complete kit
- [X] T054 [P] [US4] Create the stealing pose in jogo/visao/poses.gd and the shadow pulled from the opponent in jogo/visao/efeitos/apostador/apostador_visao.gd
- [X] T055 [US4] Make the visuals of each special follow the special in use, not the fighter's passive: weapon wheel in jogo/visao/efeitos/arsenal/arsenal_visao.gd, paint in jogo/visao/efeitos/tinta/tinta_visao.gd, title in jogo/visao/luta_visao.gd
- [X] T056 [P] [US4] Generate the stealing sound in ferramentas/gerar_sons.py and play it in jogo/visao/som_luta.gd
- [X] T057 [US4] Run the full suite, compare the tournament with specs/003-apostador/base/torneio.txt, capture the steal against the three fighters and the mirror match in docs/capturas/apostador/
- [X] T058 [US4] **GATE**: the user plays quickstart stage 4 and approves; note it in specs/003-apostador/medicoes.md

**Checkpoint**: complete kit

---

## Phase 7: User Story 5 - Recognise him (Priority: P3)

**Goal**: own look, own scenes, on the selection screen with "TESTE", played by the bot too

**Independent Test**: his still silhouette next to the other three

### Tests for User Story 5

- [X] T059 [P] [US5] Failing tests in testes/telas/test_escolha.gd: he is listed for both sides, carries "TESTE" only while the label is on, and turning it off changes no rule (FR-014)
- [X] T060 [P] [US5] Failing tests in testes/bot/test_bot_apostador.gd: over a set of fights the bot uses chain, the three powers and the special against each fighter; never acts on a number before the die stops; opponents walk out of the explosion and dash out of the hole (FR-015)

### Implementation for User Story 5

- [X] T061 [US5] Add data-model.md `DadosLutador.em_teste` in jogo/regras/dados/dados_lutador.gd, turn it on in dados/lutadores/apostador.tres and show him in jogo/telas/escolha.gd and jogo/telas/ficha_lutador.gd, with all buttons fitting at 1080p
- [X] T062 [US5] Implement power choice, stolen special range, chain plan and escapes, with no extra random draw in old fights, in jogo/bot/bot.gd and jogo/bot/bot_poderes.gd until T060 passes
- [X] T063 [P] [US5] Build the provisional look, with hood, black overcoat with two tails and a white mask of original design, in arte/modelos/lutadores/apostador.py and export arte/modelos/lutadores/apostador.glb (FR-016)
- [X] T064 [P] [US5] Create entrance, taunt and victory in jogo/visao/cenas.gd, with their effects in jogo/visao/efeitos/apostador/apostador_visao.gd and sounds in jogo/visao/som_luta.gd; testes/visao/test_show.gd covers him from T061 on
- [X] T065 [US5] Capture the selection screen, the three scenes and the four silhouettes side by side in docs/capturas/apostador/ and fix what looks weak

**Checkpoint**: he is in the normal game, for player and bot

---

## Phase 8: Polish & final gate

- [X] T066 Add his 3 pairs to ferramentas/torneio.sh and ferramentas/torneio_resumo.py, run 300 fights per pair, tune only his files in dados/, and note the result in specs/003-apostador/medicoes.md; outside 40% to 60% is recorded and does not block (SC-005)
- [X] T067 Compare the 3 old pairs with specs/003-apostador/base/torneio.txt one last time; must be identical (FR-017)
- [X] T068 Add a stolen special with six dice to the stress mode of ferramentas/medir_quadros.gd, including six 4s and six 6s, and measure it alone, plus a full match, at 1080p; note in specs/003-apostador/medicoes.md (SC-006)
- [X] T069 Run ferramentas/maratona.gd with him against each fighter and against himself; no node or object left over between matches
- [X] T070 [P] Record new sounds, model and any downloaded asset in docs/CREDITOS.md
- [X] T071 Go through quickstart.md from start to end and fix what differs
- [ ] T072 **EXIT GATE**: the user plays 5 fights, approves, and says what each number does without looking; note it in specs/003-apostador/medicoes.md (SC-001, SC-007)

---

## Phase 9: Changes asked after the first play (2026-12-23)

The user played, liked him and asked for three changes. They replace what spec.md says about the slash going straight
ahead (US2 scenario 2, FR-006); spec.md is the user's to edit.

- [X] T073 Failing tests in testes/regras/test_mira.gd: every thrown or fired power of every fighter goes to where the opponent is when it leaves, at any side and height, and can still be dodged after that
- [X] T074 Failing tests in testes/regras/test_dados_sombra.gd and testes/bot/test_bot_apostador.gd: dice leave during any hit, power or special of his without stopping it, and the bot does it too
- [X] T075 Dice in parallel in jogo/regras/combate.gd, jogo/regras/poderes/poder.gd and jogo/regras/poderes/apostador.gd, with a quick left hand in jogo/visao/lutador_visao.gd
- [X] T076 Aim of slash, water and shotgun in jogo/regras/poderes/, with water and shotgun drawn along it
- [X] T077 New mask in arte/modelos/lutadores/apostador.py: a human face of engraved metal, original drawing, no animal
- [X] T078 Suite, new tournament base (aim changes the old pairs on purpose), captures; note in specs/003-apostador/medicoes.md

---

## Phase 10: New 3D model (asked by the user on 2026-12-23)

Real hero proportions and shapes, in the spirit of Overwatch, LoL and Deadlock; not rounded and not based on the current
model. The other fighters follow later in this style. The user approves the still model before any rig or animation.

- [X] T079 Keep the current model in arte/modelos/lutadores/guardados/
- [X] T080 Body, clothes, hood, mask, gloves and boots in arte/modelos/lutadores/apostador_v2/, pictures in docs/conceito/apostador_3d/
- [X] T081 **GATE**: the user approves the still model
- [X] T082 Low-poly version with baked textures, for the game's camera and frame budget (SC-006)
- [X] T083 Skeleton, poses and coat motion in jogo/visao/, keeping rules and hit areas unchanged
- [X] T084 Suite, frames, captures of every pose and power; note in specs/003-apostador/medicoes.md

---

## Dependencies & Execution Order

- Setup → Foundational → US1 → US2 → US3 → US4 → US5 → Polish. Each arrow is a user gate.
- T002 comes before any edit in `jogo/`: without it there is nothing to compare with.
- US2 does not need the chain. US3 reuses the kit file and the card of US2. The rest of the order is
  kept because of Principle V.
- US4 needs US3 (six dice). US5 needs the complete kit.
- Inside a story: tests → data → rules → visuals and sound → captures → gate.

## Parallel Opportunities

- **US1**: T006 with T008; T009 before T010; T013, T014 and T015 together after T012.
- **US2**: T023, T024 and T026 together after T022.
- **US3**: T029, T033 and T034 together; T036 with T035; T043, T044 and T047 together after T042.
- **US4**: T054 and T056 together after T052.
- **US5**: T059 and T060 together; T062, T063 and T064 together after T061.

```text
Example, US3 after the rules pass:
  T043 die and number      jogo/visao/efeitos/apostador/dado.gd
  T044 explosion and hole  jogo/visao/efeitos/apostador/{explosao_sombra,buraco_negro}.gd
  T047 sounds              ferramentas/gerar_sons.py, jogo/visao/som_luta.gd
```

## Implementation Strategy

- **MVP**: phases 1 to 3 (T001 to T017). The user flies with the chain before any power exists.
- Each later phase adds one thing to play and stops at its gate. A rejected gate is fixed before going on.
- After each phase the suite passes, the game opens without errors and the old fighters are still identical.
