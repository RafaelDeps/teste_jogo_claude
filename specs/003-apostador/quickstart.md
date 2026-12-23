# Validation guide: O Apostador

## Setup

Nothing to install. From the project root:

```bash
./testar.sh
```

Expected: 0 failures, every written test executed.

```bash
godot --path . -s ferramentas/experimentar.gd -- apostador elementos
```

Opens a fight with the chosen pair (player first). From stage 5 on, the normal game (`godot --path .`) also has him.

## Stage 0: others unchanged

Before the first edit, and again after every stage: raw tournament output of the three old pairs, 300 fights each.
Expected: identical.

## Stage 1: chain

1. Jump, jump, jump. Expected: third press pulls up; a fourth does nothing until landing.
2. Jump, jump, dash to each side, jump. Expected: flies along the dash, farther than the dash.
3. Dash, then jump, jump, jump. Expected: goes up, the early dash does not count.
4. Chain into the wall and the ceiling. Expected: stops there, stays inside.
5. Get hit during the pull. Expected: pull ends, normal reaction.
6. **Gate**: user approves the movement.

## Stage 2: cards and slash

1. Cards from near and far; slash from the other side of the arena.
2. Opponent parries both. Expected: they come back.
3. Light hits, then cards; light hits, then slash. Expected: they chain.
4. **Gate**: user beats the easy bot with these and approves.

## Stage 3: dice

1. Press Dice three times fast. Expected: three dice out, each with its number; a fourth press is denied.
2. See each number at least once and match it with the [results](research.md#7-the-six-results).
3. Escape the explosion by walking and the black hole with one dash.
4. End a round with dice on the floor. Expected: they vanish; next round starts with 3 stored.
5. **Gate**: user approves.

## Stage 4: steal

1. Full bar against each fighter. Expected: gesture, then their special; their bar drops by half.
2. Against Tinta with paint on the floor. Expected: the opponent's own paint explodes.
3. Against another Apostador. Expected: six dice, stored ones untouched.
4. **Gate**: user approves.

## Stage 5: presence

1. Selection screen: he is there with "TESTE", for player and bot, and in the random pick.
2. Entrance, taunt and victory are his own.
3. Bot plays him using chain, powers and special.
4. Tournament, 300 fights per pair: 40% to 60%. Outside that is recorded, not blocking.
5. Frames at 1080p: full match, then stress with stolen special and six dice. Expected: 99% within 16.7 ms.
6. **Exit gate**: user plays 5 fights, approves, and says from memory what each number does.

## References

[Rules](contracts/regras.md) · [Data](contracts/dados.md) · [Data model](data-model.md) · [Research](research.md)
