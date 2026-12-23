# Contract: rules added by O Apostador

Adds to the [001 rules contract](../../001-duelo-arena/contracts/regras.md). Everything there still holds. No new button:
the chain is on jump, Dice/Cards/Shadow Slash are powers 1, 2 and 3, the steal is the special.

## Order inside a step

1. Chain: decided with the other actions (item 4 of 001).
2. Black hole pull: with movement, before arena limits (item 5).
3. Dice, explosions and holes: with the other effects, before melee hits (item 6).
4. End of round: also removes dice, explosions and holes (item 7).

## Events

Appended to `Evento.Tipo`; existing values keep their order.

| Type | When | Fields |
|---|---|---|
| `CORRENTE` | pull starts | `nome` = `cima` or `lado` |
| `DADO_PAROU` | die stopped; number may be shown | `posicao`, `forca` = number |
| `DADO_RESOLVEU` | effect of the number happens | `posicao`, `forca` = number |

Reused: `PODER_SAIU`, `PODER_NEGADO` (no stored die), `EFEITO_NASCEU` and `EFEITO_ACABOU` with names `dado`, `cartas`,
`corte`, `leque_dado`, `explosao_sombra`, `buraco_negro`. `ESPECIAL_SAIU` comes twice in a steal: first `roubo`, then the
stolen special.

The view and the bot MUST NOT use `Efeito.numero` before `DADO_PAROU`.

A parry on one card also returns the others of the same fan or ring within 2 m: shots with `Efeito.leque` share the
parry and count as one hit going back.

## Aim (every fighter)

A thrown or fired power goes to where the opponent is when it leaves, at any side and height, and never follows them
after that. New ones use `Efeitos.atirar` (shots) or `Efeitos.mirar` with `Lutador.mira` (instant ones).

- Shots (fire, spray, cards, slash) and the shotgun aim on the step they leave.
- Water is instant along the line, so its aim locks `TRAVA_DA_AGUA` steps before, and a dash in that window escapes.
- Rock, can, turret and hammer are not aimed shots and did not change. Specials already followed the opponent.

## Dice in parallel

During `ATACANDO` or `EM_ESPECIAL`, a press on Dice throws one at once and changes nothing in the action: same step, same
hit, same chain window. It waits in its own buffer (`dado_guardado`), so it does not erase the next hit. Free, he still
uses the throwing gesture. Stunned, thrown, getting up, dashing before `dash_cancela` or on the chain, he cannot throw.

## A stealable special

Any special, present or future, MUST:

1. be fully described by its `DadosPoder` and run by `Especial.agir`, chosen by `nome`;
2. work for any `Lutador`, without reading `dados.passiva`, `dados.poderes` or a resource only its owner has;
3. if it uses things in the arena, take the owner's when it is his own special and anyone's when stolen;
4. have its pose, sound and visual chosen by `golpe_atual.nome`, not by the fighter.

A test goes through every fighter of the selection screen, steals the special and compares the damage with the original.
A new fighter is covered just by being on that list.

## Bot

`bot.decidir` keeps its contract. With no chain, die, explosion or hole in the fight it MUST make the same decisions and
the same number of random draws as before.
