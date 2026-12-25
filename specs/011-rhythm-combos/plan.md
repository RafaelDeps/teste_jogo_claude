# Implementation Plan: Combos by order and rhythm

**Branch**: `001-duelo-arena` (same working branch) | **Date**: 2026-12-24 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/011-rhythm-combos/spec.md`

## Summary

Each fighter gets a list of seven commands made of light, heavy and pauses. The list becomes a tree, and each press walks through it: the attack that comes out depends on the
order and on whether there was a pause. The 84 signature attacks are data over what the rules already do (area, several hits, slowness, poison, throwing), with movement, effect
and sound of their own. Two deliveries: the system with Sombra and Arsenal, for the user to play and approve; then the other ten. Reasons in [research.md](research.md).

## Technical Context

**Language/Version**: typed GDScript, Godot 4.8

**Primary Dependencies**: none new

**Storage**: values in `dados/golpes/*.tres`, `dados/lutadores/*.tres`, `dados/geral.tres`, `dados/bot/*.tres`

**Testing**: GdUnit4 through `./testar.sh`; tournament, walk, disorder and measuring tools of the project

**Target Platform**: PC, 1080p, reference laptop (RTX 3050 6 GB, i5-13420H)

**Project Type**: desktop game

**Performance Goals**: 60 frames per second with four fighters; visible reaction within 50 ms; opening and entering a fight at most 10% slower

**Constraints**: rules stay pure and deterministic; no shader text changes; no new key; full blue on the body stays with the parry

**Scale/Scope**: 12 fighters, 84 signature attacks, 76 places with common attacks, about 130 poses, 85 sounds, 3 small new objects, 1 new page in the pause

## Constitution Check

| Principle | How | Before | After design |
|---|---|---|---|
| I. Fight first | The first delivery is only two fighters, to judge the feeling of the rhythm before making 70 more attacks. Response measured | ok | ok |
| II. Test before code | Tree, rhythm, hold, air, limits, defense, bot and data start with a failing test. Fighters without a list must give the result of today | ok | ok |
| III. 60 frames | Fixed steps, no draw of luck in the rules; tree built once; four fighters measured in each delivery | ok | ok |
| IV. Attitude | Movement, effect and sound for each attack; the pause has its own signal; pictures checked for both bodies visible | ok | ok |
| V. Little and excellent | A lot of content, asked for by the user ("more than five, the time is not a problem"). The second delivery only starts with the first one approved. Rank of style left out (FR-016) | ok | ok |
| VI. Nothing disappears | Leaves: the same 4 light attacks for those who get a list, and the throw of the first heavy for seven fighters. Both in the spec. Commit only with an ok | ok | ok |
| VII. Clean assets | Objects and sounds by our scripts, in `docs/CREDITOS.md`. No name or move from Devil May Cry | ok | ok |
| VIII. Learn and record | Pages read: rules, balance, animation and effects, performance, sounds, tests. New lessons recorded at the end of each delivery | ok | ok |

No violation to justify.

## Project Structure

### Documentation (this feature)

```text
specs/011-rhythm-combos/
├── spec.md
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/commands.md
├── checklists/requirements.md
└── tasks.md            # next step, /speckit-tasks
```

### Source Code (repository root)

```text
jogo/regras/
├── combos.gd               # new: press, wait, hold, end
├── arvore_combos.gd        # new: list → tree
├── combate.gd              # uses combos.gd; limit also for signature attacks; places of the area
├── movimento.gd            # holds in the air, falls together
├── lutador.gd, partida.gd, evento.gd
├── dados/                  # dados_combo.gd, dados_assinatura.gd (new); dados_lutador.gd, dados_gerais.gd
└── poderes/                # arsenal (weapon of the combo), capoeirista, entregadora, medica: passives with the new attacks
jogo/bot/
├── bot_combos.gd           # new: chooses and presses the command
└── bot.gd, dados_bot.gd
jogo/visao/
├── poses.gd, poses/        # one file of poses per fighter
├── lutador_visao.gd        # flash of the pause
├── som_luta.gd, letreiros.gd
└── efeitos/<fighter>/      # effect of each signature attack
jogo/telas/
├── lista_combos.gd         # new: page of the pause
└── menu_luta.gd, ficha_lutador.gd, preparo.gd
dados/golpes/               # shared places; dados/golpes/combos/<fighter>/ with the signature attacks
ferramentas/                # gerar_sons.py, fotografar.gd, experimentar.gd, percorrer.gd, bagunca.gd
testes/{regras,bot,visao,telas}/
```

**Structure Decision**: same division as always: rules do not know the screen, the picture only reads state and events. The rhythm gets its own file, instead of growing `combate.gd`.

## Order of work

**Delivery 1: the system, Sombra and Arsenal**

1. Tree, rhythm, slack and hold, with test fighters. The twelve still without a list: same result as today.
2. Signature attack: places, several hits, defense, limits, air.
3. Data, movement, effect and sound of Sombra and then of Arsenal; signal of the pause.
4. Bots, list in the pause, line on the screen of choice, rehearsal under the loading screen.
5. Measure: frames, response, opening, the two against the ten. Record fights, lessons.
6. **Stop. The user plays and approves the rhythm.**

**Delivery 2: the other ten**, only after the approval

7. In groups, each one with data, movement, effect, sound, pictures and a quick tournament: Ronin, Campeã, Sucateiro (heavy); Elementalista, Tinta, Invocadora (powers of the body); DJ, Entregadora, Médica, Capoeirista.
8. Full tournament at medium and hard, adjustments, frames with four, whole path with keys.
9. Record fights, lessons, and the user plays with all.

## Risks

| Risk | Sign | Answer |
|---|---|---|
| The border between quick and pause falls in the wrong place for the user's hand | the user says the wrong combo comes out | `ritmo_folga` and `ritmo_pausa` are two numbers; that is why delivery 1 stops for the user |
| Seven different lists are hard to remember | the user only uses the light one | list in the pause, one line of style; reduce equal starts |
| Lights with a longer sequence keep the enemy held too long | rounds under 30 s | life for everybody goes up, or the combo limit goes down |
| Combo in the air never ends or loses the enemy | disorder tool; pictures | the limit cuts; adjust `ar_sustenta` |
| In delivery 1 the two are far above the ten | above 62% | adjust only the two; tell the user that the other ten are still on the old system |
| Signature attack looks like a power of the same fighter (FR-006) | pictures side by side | shorter, smaller, no letters on the screen |
| 85 sounds and 84 effects make loading slower | `passeio.gd` | rehearse in pairs; load only the sounds of who is in the fight |
| 39 places ask "is it a power?" | wrong passive or bot | each one checked and with a test when it matters |
