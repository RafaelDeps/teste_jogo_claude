# Quickstart: checking the combos

Values in [data-model.md](data-model.md), commands in [contracts/commands.md](contracts/commands.md) and [spec.md](spec.md).

## Automatic

```bash
./testar.sh testes/regras/test_combos.gd
```

```bash
aprendizado/scripts/suite.sh
```

Expected: every part says `TUDO PASSOU`.

| Test | Proves |
|---|---|
| Each command of the fighters with a list, pressed at the start, middle and end of each time | SC-001, FR-001, FR-002 |
| First half of the pause connects, second half can be defended | US1, scenario 5 |
| Every possible sequence of up to 6 presses gives an attack | FR-012 |
| Early press, freeze, being hit, dash, jump, parry, power, end of round | special cases |
| Waiting and dashing releases the enemy at the usual time | R3 |
| Two on the same step, four fighters, edge of a map with gaps | special cases |
| Limits of 15 hits and 150 steps with any combo, on the ground and in the air | FR-009, FR-017 |
| 30% on the defense for signature attacks, 0 for the common ones | FR-011 |
| Data: 7 commands, at most 3 equal between two fighters, 0.13 s of warning, damage with a pause 15% to 40% higher | FR-004, FR-008, FR-010 |
| Bot: uses the commands of its level; at least 40% of the damage outside the light one on hard | FR-013, SC-008 |
| Movement hits where the rule says; every signature attack has its own movement, effect and sound | FR-005 |
| List on the pause equal to the data, on keyboard and controller | FR-014 |

## In the game

1. `godot --path .`, training with Sombra. Pause → COMBOS shows seven lines.
2. Press light four times quickly: the last punch is repeated by the shadow.
3. Press light once, wait for the flash, press twice: the fist covered in dark energy comes out.
4. The seven of Sombra, then the seven of Arsenal: the weapon leaves her back and goes back.
5. Against a medium bot: parry one of its signature attacks; defend another and see the bar drop.
6. Four fighters in the largest map, with combos all the time: both bodies and the attack remain visible.

## Measure

| What | Tool | Expected |
|---|---|---|
| Whole path with keys | `ferramentas/percorrer.gd` | "FLUXO INTEIRO CERTO" |
| Random presses | `ferramentas/bagunca.gd`, `bagunca_tela.gd` | no real error |
| Frames with four | `ferramentas/medir_quadros.gd` | 60, no late frame because of a combo |
| Response | `ferramentas/medir_quadros.gd` | at most 50 ms |
| Opening and entering a fight | `ferramentas/passeio.gd` | at most 10% longer than before |
| Balance | `ferramentas/torneio.sh 100 medio`, then `dificil` | 38% to 62%, no pair above 70%, round from 30 to 75 s |

## Only the user can say

Feeling of the rhythm, if the pause is comfortable (SC-002), whose each attack is (SC-003), if the sounds are good, and if the fight got better (SC-009).
