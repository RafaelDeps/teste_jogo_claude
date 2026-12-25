# Data Model: Combos by order and rhythm

Reasons in [research.md](research.md). Times in steps (60 per second), distances in meters.

## DadosCombo (new, `jogo/regras/dados/dados_combo.gd`)

| Field | Type | Rule |
|---|---|---|
| `titulo` | text | in Brazilian Portuguese, up to 18 letters, unique within the fighter |
| `comando` | text | grammar in [contracts/commands.md](contracts/commands.md); 2 to 6 presses; unique within the fighter |
| `golpe` | DadosAssinatura | required |
| `papel` | NENHUM, SOBE, DESCE | exactly one SOBE (ground) and one DESCE (air) per fighter |

## DadosAssinatura (new, child of DadosPoder)

| Field | Type | Rule |
|---|---|---|
| `nome` | name | `<id of the fighter>_<short name>`, unique in the game; movement, effect and sound use it |
| `arma` | name | weapon shown and counted by "troca quente"; empty for the others |
| `lugar` | FRENTE, EM_VOLTA, NO_CHAO | NO_CHAO: under the enemy, up to `distancia`; cannot be parried |
| `puxa` | yes/no | the attacker falls together with the enemy |
| `chama` | meters | pulls who is in front, up to this distance, while it prepares; 0 = does not pull |
| `dano_final` | number | damage of the last hit of several; 0 = same as the others |
| `efeito_passos`, `efeito_raio` | inherited | above 0: leaves a puddle of paint of this duration and size where it lands |
| `arremesso.x` | inherited | negative: throws over the attacker, to behind |
| inherited | | `recarga` = 0; `corpo_a_corpo` = true; `preparo` >= 8 (FR-010); `aparavel` = true, except NO_CHAO or one that holds the enemy |

If its command is the beginning of another one: `arremesso` = 0 and `atordoamento` > 0.

## DadosLutador (changed)

| Field | Rule |
|---|---|
| `combos` | empty (as today) or exactly 7; at least one with light alone and no pause, at least one with a pause |
| `jeito` | one line, up to 48 letters, for the screen of choice |
| `leves` | 4 or 5 |
| `leve_ritmo`, `pesado_abre`, `pesado_meio`, `aereo_2`, `aereo_3` | required only when the list uses the place |

Between two fighters: at most three equal commands (FR-004).

## ArvoreCombos (new, built from the list, not saved)

Node: `golpe`, `filhos` (key: light or heavy, with or without a pause), `tem_pausa`, `fim`, `titulo`. Roots: ground and air. Built once per fighter and never changed in a fight.

## Lutador (changed)

| Field | Meaning |
|---|---|
| `combo_no` | current node; 0 = no combo. Replaces `indice_leve` and `proximo_leve` |
| `combo_espera` | steps since the end of the attack; 0 while attacking |
| `combo_em` | enemy held by the pause; -1 = none |

All three enter `resumo()` and are reset in `partida.gd`.

### Transitions

| From | Event | To |
|---|---|---|
| no combo | light or heavy | first node of that button, on the ground or in the air |
| attack | hit, and a next node without a pause is asked for | next node, canceling |
| attack | end | wait, `combo_espera` = 1 |
| wait, 1 to 4 | press | node without a pause; if there is none, first node |
| wait, 5 | | `RITMO_ABRIU`, if the node has a pause |
| wait, 5 to 22 | press | node with a pause; if there is none, first node |
| wait, 23 | | no combo |
| any | jump, dash, power, special, parry, defense, taunt, being hit, end of round, going from ground to air or back | no combo |

Walking does not end the wait.

## DadosGerais (changed)

| Field | Value |
|---|---|
| `ritmo_folga` | 4 |
| `ritmo_pausa` | 18 (at least 15, FR-002) |
| `ar_sustenta` | 4.0 m/s, the same as the lift of the attack in the air |

## DadosBot (changed)

| Field | Easy | Medium | Hard |
|---|---|---|---|
| `repertorio` | LEVES | SEM_PAUSA | TUDO |
| `le_pausa` | no | no | yes |

`combo` stays: 2 hits on easy, no limit from the list on the others.

## Evento

New at the end: `RITMO_ABRIU` (`quem`). `GOLPE_INICIOU` now also carries the name of the attack, for its sound.

## Starting values

Common places, equal for all:

| Attack | Prepare + active + recover | Damage | Stun | Note |
|---|---|---|---|---|
| `leve_5` | 5+3+12 | 35 | 22 | |
| `leve_ritmo` | 8+3+12 | 40 | 24 | |
| `pesado_abre` | 14+4+22 | 110, as the heavy of today (FR-007) | 30 | does not throw |
| `pesado_meio` | 9+4+16 | 60 | 28 | does not throw |
| `aereo_2` / `aereo_3` | 6+4+12 | 45 / 50 | 26 | |

Signature attacks, by role. Each one starts here and moves for its own identity:

| Role | Prepare + active + recover | Damage | Effect |
|---|---|---|---|
| light alone | 9+4+20 | 70 to 150: the shorter the command, the stronger | throws |
| ends in heavy, no pause | 12+5+22 | 100 to 120 | opens space, slows or covers an area |
| with a pause, in the middle | 10+4+20 | 110 to 140 | throws or passes through |
| with a pause, big blow | 16+5+26 | 150 to 190; 80 to 110 if the command starts with heavy, which already gave 110 | throws far |
| up | 10+4+18 | 60 | lifts 11 m/s, can be canceled by a jump |
| in the air | 8+4+16 | 70 | throws a short way |
| down | 10+8+18 | 90 | throws to the floor |

First delivery:

| Name | Damage | Shape and effect |
|---|---|---|
| `apostador_eco` | 45 + 40 | 2 hits, the second is the shadow; throws |
| `apostador_punho` | 130 | reach 2.4, goes through the enemy |
| `apostador_garra` | 100 | on the floor, up to 4 m; slows for 1 s; cannot be parried |
| `apostador_braco` | 170 | reach 3.0, radius 1.2; throws far |
| `apostador_gancho` | 60 | lifts |
| `apostador_baralho` | 3 x 26 | three cuts with the cards |
| `apostador_mergulho` | 90 | falls on the enemy |
| `arsenal_coronha` | 100 | weapon: shotgun; throws |
| `arsenal_giro` | 115 | hammer; all around, radius 2.2 |
| `arsenal_queima_roupa` | 110 | shotgun; reach 2.6, throws and pushes her 1 m back |
| `arsenal_racha` | 95 | hammer; from above, throws far |
| `arsenal_chave` | 60 | wrench; lifts |
| `arsenal_pistolas` | 2 x 22 + 35 | two shots and a kick |
| `arsenal_coice` | 90 | shotgun; both fall |

Check on the whole list, by simulation: the best combo with a pause gives 15% to 40% more than the one with light alone, already with the damage that falls along the combo (FR-008), and none goes beyond 35% of the smallest life (SC-006).
On paper, with the values above: Sombra 164 with light alone and 213 with `L L ... H` (+30%); Arsenal 150 and 205 with `H ... H` (+37%).
