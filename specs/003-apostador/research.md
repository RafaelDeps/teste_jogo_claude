# Research: O Apostador

No open NEEDS CLARIFICATION. Each item: decision, why, what was rejected.

## 1. Chain as a new state

- **Decision**: new state `PUXADO`, added at the end of `Lutador.Estado`, with fixed duration and speed, no gravity and
  no immunity. Other fighters never enter it: it needs `DadosLutador.corrente`.
- **Why**: a pull is not a dash (dash gives 6 immune steps and accepts attacks midway) and not a jump (jump keeps air
  control). Appending keeps the existing enum numbers.
- **Rejected**: raising `pulos` to 3 (no direction, and Elementos already is that); reusing `DASH` (immunity, charge).

## 2. Which way the chain goes

- **Decision**: a dash made in the air with no jumps left stores its real direction and opens an aim window. The window
  stays full while the dash lasts and then counts 15 steps (0.25 s). With the window open the chain follows that
  direction; otherwise it goes up. Jump becomes valid during such a dash.
- **Why**: matches FR-002 even when an attack cuts the dash short. A dash made before the second jump never opens it.
- **Rejected**: reading the stick at the press (spec says the dash decides).

## 3. Chain numbers

- Dash today: 14 steps at 20 m/s = 4.7 m. Directional pull: 16 steps at 26 m/s = 6.9 m.
- Up: 12 steps at 16 m/s = 3.2 m, leaving at 5 m/s (+0.4 m). From the top of a double jump (4.1 m) that peaks near
  7.7 m, under the 8 m ceiling.
- Bodies pass through each other during the pull, as in a dash, so it never pushes the opponent.
- Touching the ceiling ends the upward pull. The wall removes only the outward speed, as today.

## 4. Cards and slash on the existing projectile

- **Decision**: both use `Efeito.Tipo.RAJADA`, which already flies, hits, is blocked, returned by parry and hits
  turrets. The three cards share `salva`, so they count as one hit. New optional field `meia_largura` turns the round
  hit area into a wide one, for the slash.
- **Why**: parry, bot defense and turret rules come for free and already tested.
- **Contact explosion** is visual: the damage is the card's own. An area blast would hit twice and could not be parried.
- **Aim**: cards aim at the opponent's body, including height; the slash goes level along his facing direction.
- **Rejected**: a new projectile type (duplicates about 60 lines and the parry rule).

## 5. Dice as stored charges

- **Decision**: `DadosPoder.cargas` (default 1) and `Lutador.guardados`. With more than 1 charge, `recargas` times the
  next charge instead of blocking the power, the same way dash charges already work.
- **Three fast presses**: only one command is buffered, so the throw accepts another Dice press as soon as the die has
  left the hand. With a 9-step cadence and an 8-step buffer, presses 6 or more steps apart (10 per second) all come out.
- **Rejected**: a queue of commands (changes input rules for everyone).

## 6. Die life

- **Decision**: number drawn from `luta.rng` when thrown; the die flies, bounces and rolls, is forced to stop after a
  maximum time, shows the number for 30 steps (0.5 s, spec asks 0.4 s) and only then resolves.
- **Why at the throw**: the visual can roll to the right face. The number is in the state from the start, so the bot
  only reads it after the die stops, delayed like everything else it sees.
- **Fairness**: `randi_range` is uniform. In 6,000 rolls the spread is about 0.5 points, well inside 15% to 18.5%.
- **Side effect**: none for old fights; nobody else draws from the match randomness in a different order.
- **Rejected**: Godot physics bodies (not deterministic, outside the pure rules).

## 7. The six results

| Number | Decision |
|---|---|
| 1 | Existing `EXPOSTO` state with knockback away and a small hop. Open the whole time, no wall damage, no immunity on landing. `ARREMESSADO` was rejected: it brings wall damage and an immune get-up |
| 2 | Countdown on the fighter that multiplies walking speed; renewing sets the time again |
| 3 | Heal up to the life he started the round with, which is lower in a tie-break. Never revives |
| 4 | 12 projectiles in a circle sharing one `salva` |
| 5 | Column on the ground where the opponent was, 36-step warning, radius 1.8 m. Walking out from the center takes about 20 steps |
| 6 | 20-step opening without pull or damage, then up to 120 steps of pull |

- A **1** while stunned, thrown, getting up, already open, or during a special does nothing. The spec lists the first two;
  the special is added here because an ult is never cut by any other rule.

## 8. Black hole pull

- **Decision**: extra horizontal displacement inside `Movimento.mover`, before `Arena.limitar`, like Tinta's floor speed.
  Up to 6 m/s near, fading to zero at 5 m. Nearest hole only. No pull on who is dashing, being pulled by a chain,
  getting up, submerged or in a special. First touch hits once, throws the opponent out and closes the hole.
- **Why**: moving before the arena limits means nobody leaves the arena or enters the wall. Walking (8 m/s) still beats
  it slowly, and one 4.7 m dash leaves its reach from the touching edge.
- **Rejected**: changing velocity (would build up and act on thrown fighters); damage over time (chains with combos).

## 9. Steal

- **Decision**: the special `roubo` has no hit. When its gesture ends, the opponent's charge is halved and
  `Especial` starts the opponent's own special on him, from its first step, with its own warning.
- **Why it covers future fighters**: executor, poses and effects are already chosen by the special's name. The contract
  forbids a special from depending on who owns the kit; a test steals the special of every fighter in the list.
- **Tinta**: `explodir` only looks at the owner's paint. When the special is stolen it accepts any owner; Tinta against
  Tinta keeps today's rule.
- **Interruption**: specials are immune from start to end, and the gesture follows that. Only the end of the round
  interrupts it, and then the charge is kept.
- **Opponent without a special** (training dummy): denied without spending the bar.
- **Mirror match**: six dice fall from above on a hexagon, resolving 8 steps apart so each number can be read.

## 10. Bot

- **Decision**: special range read from the opponent's special; a new plan for the chain (jump, jump, optional dash,
  chain) to escape corners or close distance; walk away from the announced explosion and dash out of the black hole.
- **Constraint**: no extra random draw when the fighter or effect is not present, or old fights would change.

## 11. Proof that the others did not change

- **Decision**: save the raw tournament output of the 3 old pairs (300 fights each) before the first edit and compare
  after each stage. The tournament is deterministic, so any difference is a real change.
- **Rejected**: a permanent test with recorded values: it would break on every future balance change.

## 12. Look

- **Decision**: provisional model on the shared body script: hood, plain white mask with an original cut, coat with two
  tails using the ribbon that already exists. Final model only after the user approves the art style.
- **Theme**: near-black with a bright violet rim, white numbers with thick outline.
