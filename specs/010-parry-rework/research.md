# Research: Parry on its own key and chip damage

Numbers in steps: 60 steps are one second.

## R1. How the parry enters the command

- **Decision**: new action `APARAR` at the end of `Comando.Acao`, read by the same path as jump or dash (`Leitor.ACOES`, `comando_guardado`).
- **Rationale**: the edge of the press, holding without repeating and the short memory of 8 steps for early presses already exist for every action. At the end of
  the enum, no saved number changes, and pressed together with another action it wins, which is what a defensive key should do.
- **Care**: two places in `combate.gd` treat every action from `PODER_1` up as a power. They must ask by name (`Comando.e_poder`).
- **Alternatives**: a boolean like `defender` needs its own edge detection and memory, exactly the code of today that we want to remove.

## R2. A state of its own

- **Decision**: state `APARANDO`, at the end of `Lutador.Estado`, lasting 30 steps: 15 in which the parry is valid, then 15 of opening. `janela_parry` counts the
  valid part. The opening is the rest of the same state.
- **Rationale**: the defense stops knowing about the parry (FR-002). One state with a duration already ends by itself, is cleared by any hit and shows in the
  picture. No branch for the miss: it is what happens when nothing arrives.
- **Alternatives**: reuse `EXPOSTO` for the miss: 30 steps, too long, and has the look of who was parried. Keep it inside `DEFENDENDO`: it is the problem
  reported.

## R3. Volleys and "free at once" together

- **Decision**: a success puts the fighter in `LIVRE` (or back to the defense, if the key is held) and renews `janela_parry`. The parry is valid while
  `janela_parry > 0` in `APARANDO`, `LIVRE` or `DEFENDENDO`. Any other action, or a hit received, clears it.
- **Rationale**: the spec asks for both: acting at once and one tap for the whole volley. After a success there is no miss to pay, because the state is no longer
  `APARANDO`. The blue energy follows `janela_parry`, so it always tells the truth.
- **Consequence**: right after a parry, someone holding the defense can parry again for 15 steps. The window can only have been opened by G, so a player who
  only uses Ctrl never parries (SC-004).

## R4. Where it can start

- **Decision**: from `LIVRE` (ground and air) and from `DEFENDENDO`, even while still held by a defended hit. Not from an attack, a dash, a stun or a throw; there
  the press waits its 8 steps in memory.
- **Rationale**: FR-005. Being allowed between the hits of a defended sequence gives a way out of the pressure, which is when chip damage hurts most.
- **Movement**: on the ground it brakes, in the air it keeps the momentum, as today.

## R5. Chip damage

- **Decision**: two values replace `defesa_reducao`: `defesa_passa_poder` 0.30 and `defesa_passa_comum` 0.0. What decides is the type of the attack: `DadosPoder` is an
  ability, any other `DadosGolpe` is common.
- **Verified**: of the 71 attacks in `dados/golpes`, only six are not `DadosPoder` (or its child `DadosDado`): `leve_1` to `leve_4`, `pesado` and `aereo`. Beasts, turrets, volleys, specials and
  returned shots are all abilities. No list by name is needed.
- **Several hits**: each one already carries its share of the damage, so 30% of each adds up to 30% of the total.
- **Bar of the special**: filled by the damage that really went through, as today. Defended common attacks now fill nothing for either side; the tournament
  tells if that matters.
- **Event**: `DEFENDIDO` keeps its meaning and its `forca` is the life lost. Zero means nothing went through, so no new event is needed for the chip.

## R6. Blue energy

- **Decision**: use what the fighter's material already has: the color of the flash (`cor_clarao` and `clarao` in `heroi.gdshader`) and the color of the outline (`cor` in
  `casca.gdshader`). Body tinted blue, outline in bright blue. Plus a pose and a ring from the existing stock.
- **Rationale**: no shader text changes. Changing one would make every computer prepare all drawings again (47 s at the next opening, measured in 009), and
  a new layer would weigh with four fighters. The outline is dark in all twelve, so a bright one is recognizable even on blue clothes.
- **Alternatives**: a new translucent shell around the body: prettier, but pays both costs. It stays as the next step if the user finds this weak.
- **Defense**: its ring and sparks are light blue today (`impacto.gd`). They become cream; when life goes through, orange chips are added.

## R7. Life bar

- **Decision**: a separate trail per fighter, orange, for the part lost through the defense. It waits a moment and drains like the white one of the full hits.
- **Rationale**: the panel of 009 only draws again the piece whose values change; one more value in the same piece keeps that working.

## R8. Sounds

- **Decision**: two new sounds at the end of the list of `gerar_sons.py`: `parry_abre` (short rising hum) and `parry_erra` (dull falling breath). Success keeps
  `defesa_perfeita`, the defense keeps `defesa`.
- **Rationale**: at the end, the old sounds come out identical (recorded in `aprendizado/sons.md`).

## R9. Bots

- **Decision**: `defesa_perfeita` of the difficulty becomes `parry`, same values. The bot presses G when the hit is about 8 steps away, in the middle of the
  window, waiting if it saw it earlier. Guessing at close range stays for those who react late (medium sees 18 steps late).
- **Removed**: the rule that forbade a late defense from becoming a lucky parry (`_golpe_chegando`). It can no longer happen. The bot will defend more, easy
  included, so difficulty tests decide whether `erro` needs adjusting.
- **Chip**: against an ability that cannot be parried, it prefers dodging (from 35% to 60%) to defending.
- **Punishing a miss**: seeing `APARANDO`, it attacks only if its hit lands after the window and before the end of the opening. Easy, 28 steps late, never manages.

## R10. Keys

- **Decision**: G for `aparar`, F for `especial`, where it always was (final word of the user on 2026-12-24; the first request had been F for the parry). On the controller, the parry takes the down button of the directional pad (12); left (13) is the other one free.
  The special keeps the click of the left stick.
- **Rationale**: every main button is taken. The panel reads the key from the input map by itself; only the line of hints is written by hand.

## R11. Tests that describe the old rule

- **Decision**: `test_parry.gd`, `test_parry_poderes.gd`, `test_defesa.gd`, `test_bot_parry.gd` and the loose cases in Sombra, Rōnin and Invocadora are rewritten for the new rule, each
  keeping what it protected. Recorded fights are recorded again only after everything else passes.
- **Rationale**: Constitution II forbids loosening a test just to pass. Here the rule changed by request; the list of what changed goes in `medidas.md`.
