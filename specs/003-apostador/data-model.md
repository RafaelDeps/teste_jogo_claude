# Data Model: O Apostador

Extends the [001 model](../001-duelo-arena/data-model.md). Times in steps (60 per second), distances in meters.

## Balance data (read only during a fight)

### `DadosCorrente` (new resource)

| Field | Rule |
|---|---|
| `passos_cima`, `velocidade_cima`, `saida_cima` | upward pull: duration, speed, speed left at the end; all > 0 |
| `passos_lado`, `velocidade_lado` | directional pull; `passos_lado * velocidade_lado` > dash distance in `DadosGerais` (checked by a data test) |
| `janela` | steps after the dash ends in which the chain still follows it; >= 0 |
| `troca` | steps after an upward chain starts in which a dash still turns it to the dash's side, spending the charge; >= 0 |

### `DadosLutador` (changed)

| Field | Rule |
|---|---|
| `corrente: DadosCorrente` | null for everyone else. Chain exists only when set |
| `em_teste: bool` | false by default. Only changes the label on the selection screen |

### `DadosPoder` (changed)

| Field | Rule |
|---|---|
| `cargas: int` | 1 by default, >= 1. Above 1 the power is stored and `recarga` is the time per charge |
| `meia_largura: float` | 0 by default, >= 0. Half width of a projectile, across its flight |

### `DadosDado` (new, extends `DadosPoder`)

| Field | Rule |
|---|---|
| `quique`, `atrito` | 0 to 1; speed kept on a bounce and while rolling |
| `passos_rolando` | > 0; the die is stopped by force after this |
| `passos_mostrando` | >= 24 (0.4 s) |
| `azar_recuo`, `azar_salto`, `azar_passos` | result 1: knockback, hop speed, time open; `azar_passos` > 0 |
| `pressa_fator`, `pressa_passos` | result 2; factor > 1, time > 0 |
| `cura` | result 3; > 0 |
| `leque`, `explosao`, `buraco: DadosPoder` | results 4, 5, 6; required. `leque.aparavel` true, the other two false |

`DadosPoder` fields reused: ring size is `leque.batidas`; warning of explosion and hole is `preparo`; hole life is
`efeito_passos`, pull reach `distancia`, pull speed `velocidade_tiro`, touch radius `raio`.

## Fight state

### `Lutador` (changed, all included in `resumo()`)

| Field | Rule |
|---|---|
| `corrente_usada` | true after use; cleared on landing and at round start |
| `rumo_corrente` | real direction of the last aiming dash |
| `janela_corrente` | steps left to follow that direction; full while the dash lasts, then counts down |
| `guardados[3]` | charges of each power; start full, 0 to `cargas` |
| `pressa` | steps of speed left; 0 to `pressa_passos` |
| `pressa_fator` | speed multiplier while `pressa` > 0 |
| `vida_maxima` | life at the start of the round; limit of any heal |

### New state `PUXADO`

| From | When | To |
|---|---|---|
| `LIVRE`, `DASH` made with no jumps left, `ATACANDO` that connected and allows jump | jump pressed, in the air, no jumps left, `corrente_usada` false | `PUXADO` |
| `PUXADO` | time ends, or the ceiling is reached | `LIVRE` |
| `PUXADO` | hit | `ATORDOADO` / `ARREMESSADO`, as usual |
| `PUXADO` | result 1 | `EXPOSTO` |

Vulnerable, ignores gravity, does not collide with the other body, accepts no action (presses are buffered as usual).

### `Efeito` (changed)

New types at the end of the enum: `DADO`, `EXPLOSAO`, `BURACO`. New field `numero` (0, or 1 to 6 on a die), in `resumo()`.

| Type | Life |
|---|---|
| `DADO` | flying and rolling → stopped (`DADO_PAROU`) → showing the number → resolves and disappears |
| `EXPLOSAO` | warning on the ground → one hit on whoever is inside → ends |
| `BURACO` | opening, harmless → pulling → ends by time or on the first touch |

Invariants:

- A die never collides with anyone and always stays inside the arena.
- `DADO`, `EXPLOSAO` and `BURACO` are removed the moment the round ends, with no effect.
- An effect keeps working after its owner is hit.
- At most one black hole acts on a fighter: the nearest.

## Special: steal

```text
bar full, opponent has a special and is not in one
  → EM_ESPECIAL with `roubo` (bar goes to 0)
  → gesture ends: opponent.especial /= 2
       ├─ opponent's special is not `roubo` → EM_ESPECIAL with that special, from step 1
       └─ opponent's special is `roubo`     → six dice created, back to LIVRE when the gesture recovers
```

`Lutador.golpe_atual` is always the special being performed. A special is stolen when `golpe_atual` is not
`dados.especial`; that is computed, not stored.
