# Research: Combos by order and rhythm

Phase 0. Every number is a starting value and lives in `dados/`. Read before deciding: the code of the rules, bot, poses, effects, sounds and menus, and the pages of
`aprendizado/` about rules, balance, animation and effects, performance, sounds and tests.

## R1. How a sequence is recognized

- **Decision**: each fighter has a list of combos written as text (`"L L ... P"`, with `ar:` in front for the air). The first time it is needed, the list becomes a tree: each
  press leads to a node, and each node has its attack. The fighter only keeps the number of the current node. A fighter with no list gets the tree of today (L L L L, heavy, air).
- **Rationale**: the tree answers at once "what comes out now", "is there a pause to signal here" and "which presses are left", for the player, the bot and the list on the
  screen. The ten fighters of the second delivery go on fighting as today while the first two are tested.
- **Alternatives**: comparing the history of presses with every combo at each step (slower, and ambiguous when one command begins another); one script per fighter (84 rules to test).

## R2. What counts as a pause

- **Decision**: the time is counted from the **end** of the attack. Steps 1 to 4 still count as without a pause (`ritmo_folga`). Steps 5 to 22 are the pause (`ritmo_pausa` = 18
  steps, 0.30 s). After that the combo is over. A light or heavy pressed at any moment during the attack is kept until it can come out, and counts as without a pause.
- **Rationale**: with an attack of 18 steps, the border is about 0.37 s after the previous press, plus the freeze of the impact, which does not count. Whoever presses quickly
  never crosses it by accident, and whoever waits does not need to hurry. Counting from the end makes the feeling equal after short and long attacks. Today a press after a
  miss is only worth something at the exact step in which the attack ends, and an early one is forgotten after 8 steps: both would make the rhythm feel broken.
- **Alternatives**: counting from the press (the pause would be shorter after long attacks); three rhythms (hard to read, refused in the spec).

## R3. The enemy during the pause

- **Decision**: while the attacker waits, free and with a pause possible, an enemy stunned by that attacker stays stunned until the middle of the pause. Pressing in the first half
  also holds them until the new attack lands. Any other action, or the second half, releases the enemy at the usual time.
- **Rationale**: it delivers exactly what the spec asks (first half connects, second half can be answered). Raising the stun in the data would do the same, but would also make
  every slow power sure to hit after a single light attack.
- **Alternatives**: longer stun in the attacks (above); no hold (the pause would never connect: stun ends 26 steps after the attack starts and the pause opens at 23).
- **Limit**: the 15 hits and 150 steps go on counting, so waiting costs time of the combo.

## R4. Which attack comes out at each press

- **Decision**: a node that ends a command has the signature attack. The others have a common attack by place: `leves[n]` for lights in a row, `leve_ritmo` for a light after a
  pause, `pesado_meio` for a heavy in the middle, `pesado_abre` for a heavy that starts a command, `aereo`, `aereo_2`, `aereo_3` in the air. All fighters share the numbers of these and each one has their
  own movements (FR-015).
- 84 signature attacks and 76 places with common attacks, 160 nodes in all; from 11 to 16 per fighter.
- **A command that is the beginning of another** happens in Tinta (`L H L`), Campeã (`H H`) and Sucateiro (`H H`). There the signature attack must hold the enemy, not throw them.
  This changed two lines of the proposal: Campeã swapped the two attacks (slap first, throw after the pause), and Médica's gas kick went from `L H L` to `L L H`, because `L H` already lifts.
- **Alternatives**: a common attack made for each node (76 more to balance).

## R5. Press outside the list

- **Decision**: the sequence starts again with that button. By canceling a hit, only a heavy after lights can do it (as today); in all other cases the attack has to end first.
- **Rationale**: no press is ignored (FR-012) and no endless combo appears, because canceling always goes deeper into a finite tree.

## R6. The class of a signature attack

- **Decision**: `DadosAssinatura`, child of `DadosPoder`, always by area and with no waiting time. New fields: `arma` (which weapon it uses, for Arsenal's passive
  and picture), `lugar` (in front, around, or on the floor under the enemy) and `puxa` (falls together with the enemy).
- **Rationale**: 30% through the defense, slowness, poison, mark, several hits and forward movement already work for `DadosPoder`. Almost every signature attack becomes data only.
- **What must treat it as common**: the limit of the combo (today it never cuts a power in the middle), the bot (does not count as a power used), and the panel. Each question "is it a `DadosPoder`?" of the project (39 places) is checked one by one.
- **Alternatives**: child of `DadosGolpe` with the abilities copied (repeats code); a kit function per attack (84 functions).

## R7. Combos in the air

- **Decision**: an attack in the air that hits holds both for an instant: the attacker gets the same small push upwards as the enemy. During the pause in the air gravity stays reduced, as during an attack.
  A miss holds nobody. The attack that brings down pulls the attacker along.
- **Rationale**: with full gravity, 0.37 s of pause means falling 2 m and losing the enemy.
- **Limit**: the same 15 hits and 150 steps (FR-017). A free fighter who only waits in the air without having hit falls as today.

## R8. The signal of the pause (FR-003)

- **Decision**: new event `RITMO_ABRIU`, at the end of the list, only when a combo with a pause exists from there. The picture shows a short flash (0.1 s) on the edge of the body in warm
  white, equal for the twelve, and a dry, quiet click, only for the fighter the player controls.
- **Rationale**: a single signal is learned once. The material already accepts the color of the flash, so no shader text changes. Blue stays with the parry.

## R9. Movement, effect and sound of each one

- **Movement**: poses in `Poses.DE_QUEM`, one table per fighter, as six already have. The file grows to about three times its size, so each fighter's poses go to a file of their own in `jogo/visao/poses/`.
- **Effect**: the kit of each fighter draws it with pieces that already exist (weapons, shadow, cards, water, beasts, trails). New small objects only where nothing serves: a giant arm of shadow (Sombra), a wrench (Arsenal), a car engine (Sucateiro).
- **Sound**: 84 recipes and 1 of the pause at the end of `gerar_sons.py`, made on short layers: a common body of impact and one texture of the fighter. The old ones must come out identical.
- **Rationale**: a new shader would make every computer prepare its drawings again (47 s), and new textures weigh more than everything else.

## R10. Loading and frames

- **Decision**: the rehearsal under the loading screen also plays each signature attack once, both fighters of the pair at the same time. Measure opening, entering a fight and four fighters before and after.
- **Budget**: at most 10% longer to open and to enter a fight (SC-007); about 5 MB of sound.

## R11. Bots

- **Decision**: when the first attack of a combo hits, the bot chooses one command from the list and presses it like a person would: at once, or inside the pause. Easy: only the command with light alone, two hits as today.
  Medium: commands without a pause. Hard: the whole list, preferring what fits (up when the enemy is near and it has a jump left, down when high). It may leave the combo for a power, as today.
- **Reading the pause**: hard sees the enemy waiting with its usual delay and, when released, may parry or defend, by its chance of parry.
- **Rationale**: same presses as the player (FR-013); difficulty stays in delay, mistake and repertoire.

## R12. Balance

- **Decision**: values per role, in [data-model.md](data-model.md), adjusted by simulation. First delivery: Sombra and Arsenal against the ten of today; adjust only the two. Second: the full tournament, medium and hard, 100 fights per pair and 300 for doubtful pairs.
- **Rationale**: signature attacks take 30% through the defense and give more damage, so rounds get shorter: first number to look at. If all grow together, life goes up for everybody, not the damage down one by one.

## R13. The list on the screen

- **Decision**: new button COMBOS in the pause menu opens a page with the seven commands: name, drawn buttons and a short bar for the pause, plus a mark for air, lift and bring down. The buttons follow keyboard or controller. The function of the panel already knows the controller (X and Y) but not the mouse, so the mouse with the pressed side is drawn.
  One line with the way of fighting enters the card of the screen of choice.
- **Rationale**: the text comes from the same list the rules use, so it can never be out of date.

## R14. Tests that change

- `test_combo.gd`: the 4 hits of today stay as the test of a fighter without a list. The case "after a miss it continues only at the end" stays; new ones cover the slack and the pause.
- `test_defesa.gd`: common attacks still take 0; signature attacks enter the group of 30%.
- Recorded fights: recorded again on purpose, once per delivery. Before that, the tree replaces the old sequence with the slack, the kept press and the bots still as they were: the
  recorded fights must come out **identical**. It proves that the base did not change anything.
