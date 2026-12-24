# Data Model: Parry on its own key and chip damage

## Command

| Field | Rule |
|---|---|
| `Comando.Acao.APARAR` | new, last of the enum. Edge of the press, never "held" |
| `Comando.defender` | unchanged: held |
| `Comando.e_poder(acao)` | true from `PODER_1` to `PODER_3` |

## Fighter (`Lutador`)

| Field | Rule |
|---|---|
| `estado = APARANDO` | new, last of the enum. Lasts `parry_janela + parry_erro` |
| `janela_parry` | steps in which a parry is still valid. Set to `parry_janela` by G and by each success; minus 1 per step; zero when acting, when hit and at the start of a round |
| `passos_sem_defender`, `segurava_defesa`, `parry_livre` | **removed** |
| `preso_na_defesa` | unchanged |

`aparando()` is true when `janela_parry > 0` and the state is `APARANDO`, `LIVRE` or `DEFENDENDO`. Rules, picture and bot ask this same function.

### Transitions

| From | When | To |
|---|---|---|
| `LIVRE`, `DEFENDENDO` | G | `APARANDO`, window open, event `PARRY_ABRIU` |
| `APARANDO` | hit that can be parried, window open | `LIVRE`, window renewed, event `DEFESA_PERFEITA`, rewards |
| `APARANDO` | hit that cannot be parried, or window closed | common full hit |
| `APARANDO` | window reaches zero | same state, now open; event `PARRY_ERROU` |
| `APARANDO` | duration ends | `LIVRE`, and in the same step `DEFENDENDO` if the key is held on the ground |
| `LIVRE` | defense held, on the ground | `DEFENDENDO`. In the air there is no defense |

## General values (`DadosGerais`, `dados/geral.tres`)

| Field | Value | Replaces |
|---|---|---|
| `parry_janela` | 15 | `defesa_perfeita` (8) |
| `parry_erro` | 15 | `defesa_espera` (20) |
| `parry_especial`, `parry_pausa`, `exposto` | 10, 10, 30 | unchanged |
| `defesa_passa_poder` | 0.30 | `defesa_reducao` (0.8) |
| `defesa_passa_comum` | 0.0 | the same |
| `defesa_presa` | 8 | unchanged |

Validation: `parry_janela` greater than zero; `parry_erro` not negative; the two `defesa_passa_*` between 0 and 1.

## Bot (`DadosBot`)

| Field | Easy | Medium | Hard |
|---|---|---|---|
| `parry` (was `defesa_perfeita`) | 0.0 | 0.35 | 0.9 |

Starting values, adjusted by the count of parries per round (SC-005).

## Events

| Event | `quem` | `forca` |
|---|---|---|
| `PARRY_ABRIU`, new, at the end | who pressed | 0 |
| `PARRY_ERROU`, new, at the end | who missed | 0 |
| `DEFESA_PERFEITA` | who parried | damage avoided, as today |
| `DEFENDIDO` | who defended | life lost: 0 for common attacks, chip damage for abilities |

## What each attack does

| Attack | In the parry | In the defense | In the opening of a miss |
|---|---|---|---|
| Common | parried | no life lost, pushed | full |
| Ability that can be parried | parried; shot returned | 30% | full |
| Ability that cannot (area, ground, special) | full | 30% | full |
| Grab, and what breaks the defense | full | as today | full |
| Fire, poison, gas, fall | as today | as today | as today |
