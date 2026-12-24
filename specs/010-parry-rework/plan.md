# Implementation Plan: Parry on its own key and chip damage

**Branch**: `001-duelo-arena` (same working branch) | **Date**: 2026-12-24 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/010-parry-rework/spec.md`

## Summary

The parry leaves the defense and becomes an action of its own, on G, with its own state: 0.25 s in which it is valid, then 0.25 s of opening if nothing came. The
defense only defends: common attacks take no life, abilities take 30%. The special keeps F. The blue energy uses colors that the fighter's material already accepts,
so nothing new is drawn. Bots use the same action. Reasons in [research.md](research.md).

## Technical Context

**Language/Version**: typed GDScript, Godot 4.8

**Primary Dependencies**: none new

**Storage**: values in `dados/geral.tres` and `dados/bot/*.tres`; controls in `project.godot`

**Testing**: GdUnit4 through `./testar.sh`; tournament and walk tools of the project

**Target Platform**: PC, 1080p, reference laptop (RTX 3050 6 GB, i5-13420H)

**Project Type**: desktop game

**Performance Goals**: 60 frames per second with four fighters; visible reaction within 50 ms

**Constraints**: rules stay pure and deterministic; no shader text changes, or every computer prepares its drawings again (47 s)

**Scale/Scope**: twelve fighters, six maps, up to four fighting; about 15 files changed, 2 sounds, no new model or texture

## Constitution Check

| Principle | How | Before | After design |
|---|---|---|---|
| I. Fight first | The request comes from playing; ends with the user playing 5 fights | ok | ok |
| II. Test before code | Every rule and bot change starts with a failing test. Tests of the old rule are rewritten, not loosened ([R11](research.md)) | ok | ok |
| III. 60 frames | Fixed steps; no new drawing; walk with four fighters measured | ok | ok |
| IV. Attitude | Blue energy, own pose and sounds; the defense loses the blue so that the fight reads better | ok | ok |
| V. Little and excellent | One state, one action. No tutorial, no key menu, no animation per fighter | ok | ok |
| VI. Nothing disappears | Removed: the wait of 0.33 s, the parry through Ctrl, the 20% of common attacks. All asked for or accepted in the spec. Commit only with an ok | ok | ok |
| VII. Clean assets | The two sounds come from our script and go to `docs/CREDITOS.md` | ok | ok |
| VIII. Learn and record | Pages read: rules, balance, animation and effects, sounds, tests, performance. New lessons recorded at the end | ok | ok |

No violation to justify.

## Project Structure

### Documentation (this feature)

```text
specs/010-parry-rework/
├── spec.md
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/controls.md
├── checklists/requirements.md
└── tasks.md            # next step, /speckit-tasks
```

### Source Code (repository root)

```text
jogo/regras/
├── comando.gd              # APARAR, e_poder
├── lutador.gd              # APARANDO, aparando(), fields removed
├── combate.gd              # opening, success, miss, chip damage
├── movimento.gd            # brakes on the ground, keeps momentum in the air
├── partida.gd              # reset per round
├── evento.gd               # PARRY_ABRIU, PARRY_ERROU
├── dados/dados_gerais.gd
└── poderes/                # places that ask for DEFENDENDO: efeitos, sucateiro, entregadora, ronin
jogo/bot/                   # bot.gd, dados_bot.gd, caminho.gd
jogo/entrada/leitor.gd
jogo/visao/
├── lutador_visao.gd        # blue energy, poses
├── poses.gd                # parry stance and miss
├── luta_visao.gd
├── som_luta.gd
├── painel.gd               # orange trail, hints
└── efeitos/impacto.gd      # defense without blue, chips
jogo/telas/preparo.gd       # rehearses the parry under the loading screen
dados/geral.tres, dados/bot/*.tres, project.godot
ferramentas/                # gerar_sons.py, fotografar.gd, medir_quadros.gd, experimentar.gd
testes/{regras,bot,entrada,visao,telas}/
```

**Structure Decision**: same division as always: rules do not know the screen, the picture only reads state and events.

## Order of work

1. **Rules and keys** (stories 1 and 3): action, state, chip damage, G and F. Tests first.
2. **Bots** use the new action. Without this the game is not playable, because the old bot parries by defending.
3. **Look and sound** (story 2), life bar and hints (story 5).
4. **Measure**: parries per round, difficulty, tournament at medium and hard, frames with four. Adjust values only.
5. **Record** fights again, write lessons, deliver everything for the user to play at once.

## Risks

| Risk | Sign | Answer |
|---|---|---|
| Common attacks weak against the defense: whoever only defends never loses to them | long rounds, or time running out | bots use powers more against someone defending; grabs already exist; last resort, user decides on a small chip |
| Fighters of many small or area powers grow (DJ, Médica, Sucateiro), those of common attacks shrink (Campeã) | tournament outside 38% to 62% | adjust the power that weighs most, little by little |
| Wide window makes the parry too strong | more than 3 per round at medium; hard wins too much | shorten `parry_janela` before touching the rewards |
| Easy bot defends better than before | difficulty tests fail | raise its `erro` |
| Defense becomes confused with the light of blue powers | pictures of the twelve | stronger outline |
