# Contract: controls and signals

## Controls

| Action | Keyboard and mouse | Controller | Behavior |
|---|---|---|---|
| `aparar` | **G** (new) | directional pad, down (new) | one press, one attempt |
| `defesa` | Ctrl | left trigger | while held; never a parry |
| `especial` | F (unchanged) | click of the left stick | one press |
| Powers | Q, E, R | unchanged | unchanged |

Text of the hints, in Brazilian Portuguese:

- Keyboard: `WASD anda   Espaço pula   Shift dash   Mouse bate   Ctrl defende   G parry` / `F especial   T provoca   Tab trava a mira   C troca   Esc pausa`
- Controller: `A pula   B dash   X leve   Y pesado   LT defende   Baixo parry` / `L3 especial   Cima provoca   R3 trava a mira   Start pausa`

Two centered lines, so that they do not cover the power buttons (seen in the pictures: one line did).

## What the player sees and hears

| Moment | Body | Around | Sound | Life bar |
|---|---|---|---|---|
| Parry valid | blue, bright blue outline, parry pose | one small blue ring at the start | `parry_abre` | - |
| Parry got it right | flash, the counter gesture of today | burst of today, "PARRY!" | `defesa_perfeita` | - |
| Parry missed | normal colors, arms down until it ends | nothing | `parry_erra` | - |
| Common attack defended | defense pose | small cream ring and sparks | `defesa` | nothing |
| Ability defended | defense pose, short orange flash | cream plus orange chips | `defesa`, heavier | orange piece that drains |

- The blue of the parry is not used by any signal of the defense.
- First visible sign within 3 frames of the press, for any of the twelve.
