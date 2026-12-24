# Tasks: Parry

## Phase 1: User Story 1 - timing (P1)

- [X] T001 [US1] Write failing tests for scenarios 1 to 6 and the stun edge case in testes/regras/test_parry.gd; update testes/regras/test_defesa.gd where 001 rules changed
- [X] T002 [US1] Implement plan.md `Lutador.janela_parry`, `Lutador.segurava_defesa`, `Lutador.parry_livre`, `Lutador.passos_sem_defender`, `DadosGerais.defesa_perfeita`, `DadosGerais.parry_especial`, `DadosGerais.parry_pausa` and `DadosGolpe.aparavel` in jogo/regras/ and dados/geral.tres

## Phase 2: User Story 2 - feedback (P1)

- [X] T003 [US2] Add flash, shake, final sound and "PARRY!" callout in jogo/visao/ and ferramentas/gerar_sons.gd
- [X] T004 [US2] Capture a parry next to a block in docs/capturas/parry/ and fix what looks weak

## Phase 3: User Story 4 - bot (P2)

- [X] T005 [US4] Write failing test that counts parries per difficulty in testes/bot/test_bot_parry.gd
- [X] T006 [US4] Add the guess plan to jogo/bot/bot.gd and tune dados/bot/; check SC-002 and SC-003

## Phase 4: User Story 3 - powers (P2, done together with 001)

- [X] T007 [US3] Failing test, then code, for returned projectiles, volleys and attacks that cannot be parried, with 001 T058 to T063, in testes/regras/test_parry_poderes.gd and jogo/regras/

## Phase 5: Gate

- [X] T008 **GATE**: the user plays and approves (SC-004) (closed by 010, played and approved on 2026-12-24)

Order: T001 → T002 → T003 → T004; T005 → T006 after T002; T007 after 001 T059.
