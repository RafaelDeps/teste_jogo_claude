# Implementation Plan: O Apostador

**Branch**: `001-duelo-arena` (feature dir `003-apostador`) | **Date**: 2026-12-23 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/003-apostador/spec.md`

## Summary

Add a fourth fighter to the existing pure simulation. The chain is a new movement state fed by optional fighter data.
Cards and slash reuse the projectile that already exists. Dice, shadow explosion and black hole are three new arena
effects. The steal is a short special that, when its gesture ends, starts the opponent's own special with the same
executor. Nothing in the other kits changes: a bot tournament recorded before the first edit must come out identical.

## Technical Context

**Language/Version**: typed GDScript, Godot 4.8 (Forward+)

**Primary Dependencies**: none new; GdUnit4 6.2.3 for tests, Blender 5.2 LTS for the provisional model

**Storage**: balance in `.tres` files under `dados/`

**Testing**: `./testar.sh`, bot tournament, screenshots and fights for visuals

**Target Platform**: PC (Linux first), keyboard and mouse or controller

**Project Type**: desktop game

**Performance Goals**: 60 frames per second at 1080p on the RTX 3050 6 GB; rules under 1 ms per step

**Constraints**: visible reaction within 50 ms; same inputs and seed give the same result; other fighters unchanged

**Scale/Scope**: 1 fighter, 3 powers, 6 die results, 1 passive, 1 special, 3 new effect types, 1 new state

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | How the plan meets it | Before | After design |
|---|---|---|---|
| I. Fight first | Chain is judged first, with a simple body and no powers; model and screen come last | OK | OK |
| II. Test before code | Every rule in `jogo/regras` and `jogo/bot` comes as a failing test, then code | OK | OK |
| III. 60 frames | Pooled effects; stress scene with the stolen special and six dice; replay hash covers all new state | OK | OK, measurement pending |
| IV. Attitude | One shadow theme with a bright rim so black still reads; own poses and scenes | OK | OK |
| V. Little and excellent | 5 stages, each played and approved before the next | OK | OK |
| VI. Nada some, nada vaza | Identical tournament for the old fighters; commits and downloads only with the user's ok | OK | OK |
| VII. Clean assets | Original mask; model and sounds from scripts kept in the project, or free assets listed in `docs/CREDITOS.md` | OK | OK |

No violations. Balance numbers of this fighter all live in `dados/`, including the ones older kits keep as constants.

## Project Structure

### Documentation (this feature)

```text
specs/003-apostador/
├── spec.md
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   ├── regras.md        # new state, events, effects; what makes a special stealable
│   └── dados.md         # new balance fields and starting values
├── checklists/requirements.md
└── tasks.md             # created by /speckit-tasks
```

### Source Code (repository root)

```text
jogo/regras/
├── corrente.gd                    # NEW: aim window, use, pull
├── poderes/apostador.gd           # NEW: KitApostador: cards, slash, dice, results, black hole pull, steal
├── dados/dados_corrente.gd        # NEW
├── dados/dados_dado.gd            # NEW: extends DadosPoder
├── dados/{dados_poder,dados_lutador}.gd     # charges, width; chain, test label
├── {lutador,combate,movimento,arena,partida,efeito,evento}.gd
└── poderes/{poder,especial,efeitos,tinta}.gd
jogo/bot/{bot,bot_poderes}.gd
jogo/visao/
├── efeitos/apostador/             # NEW: kit visuals, card, slash, die, explosion, black hole, chain
├── efeitos/arsenal/arsenal_visao.gd         # weapon wheel follows the special in use, not the passive
└── {cenas,poses,icones,painel,luta_visao,lutador_visao,som_luta}.gd
jogo/telas/{escolha,ficha_lutador}.gd
dados/golpes/                      # cartas, corte, dado, leque_dado, explosao_sombra, buraco_negro, roubo
dados/lutadores/apostador.tres
arte/modelos/lutadores/apostador.py          # provisional look
ferramentas/{experimentar.gd (NEW), torneio.sh, torneio_resumo.py, medir_quadros.gd, capturar.gd}
testes/regras/test_{corrente,apostador,dados_sombra,roubo}.gd
testes/bot/test_bot_apostador.gd
```

**Structure Decision**: same single project. `jogo/regras` and `jogo/bot` stay free of nodes, screen, sound and clock
(already enforced by `test_pureza.gd`). Test file names must stay unique across the whole project.

## Delivery order

| Stage | Story | Playable at the end | Exit gate |
|---|---|---|---|
| 0 | Base | Nothing new; tournament of the 3 old pairs recorded | Recording saved |
| 1 | US1 Chain | Fly around the arena, no powers | User approves the movement |
| 2 | US2 Cards and slash | Fight at range | User approves |
| 3 | US3 Dice | All six results | User approves |
| 4 | US4 Steal | Special against each fighter | User approves |
| 5 | US5 Presence | Provisional look, selection screen with TESTE, bot, tournament, frame measurement | SC-001 to SC-007 |

He only enters the selection screen when the kit is complete (stage 5). Until then
`ferramentas/experimentar.gd` opens a fight with any two fighters.

## Risks

| Risk | Sign | Answer |
|---|---|---|
| Chain fires when the player wanted a normal jump | Lost chains while mashing jump | It only exists with both jumps spent; tune the exit speed |
| Dice hide the fight | User loses track of the opponent | One big number per die, everything else small; at most 3 stored |
| Black hole plus combo is unfair | Tournament or user complaint | One hit closes it; it never pulls who is getting up |
| Black effects vanish on the dark arena | Screenshots | Bright violet rim and white numbers |
| Six dice at once drop frames | Stress scene with six 4s and six 6s | Pool sized for that case, results staggered |
| Old fighters change by accident | Tournament differs from the recording | Fix before going on |

## Complexity Tracking

No violations to justify.
