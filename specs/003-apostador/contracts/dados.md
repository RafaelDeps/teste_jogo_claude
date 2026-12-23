# Contract: balance files of O Apostador

Same format as the [001 data contract](../../001-duelo-arena/contracts/dados.md). Values are starting points, tuned by
playing. New fields are in the [data model](../data-model.md).

| File | Start | Recovery | Damage | Other |
|---|---|---|---|---|
| `cartas.tres` | 10 | 12 | 90 in 3 | fan of 3, 24 m/s, reach 8, cooldown 240, parryable |
| `corte.tres` | 14 | 16 | 85 | 34 m/s, reach 12, half width 1.2, cooldown 330, parryable |
| `dado.tres` | 8 | 6 | 0 | 3 charges, 480 per charge, rolls up to 45, shows for 30 |
| `leque_dado.tres` | 8 | 1 | 30 each | 12 cards in a circle, 20 m/s, reach 7, parryable |
| `explosao_sombra.tres` | 36 | 1 | 110 | radius 1.8, height 2.5, throws, not parryable |
| `buraco_negro.tres` | 20 | 1 | 100 | reach 5, pull 6 m/s, touch 0.9, lives 120, throws, not parryable |
| `roubo.tres` | 24 | 10 | 0 | gesture only |

| Result | Values |
|---|---|
| 1 | knockback 4 m, hop 5 m/s, open for 36 |
| 2 | speed x1.35 for 240 |
| 3 | heals 90 (5% of full life) |

| Chain | Values |
|---|---|
| Up | 12 steps at 16 m/s, leaves at 5 m/s |
| Dash direction | 16 steps at 26 m/s, window 15 |

`dados/lutadores/apostador.tres`: `pulos` 2, `corrente` set, `em_teste` true, `passiva` `corrente`, powers in the order
`dado`, `cartas`, `corte`, special `roubo`, shared basic hits.

## Extra validation

The test that loads every file also fails if:

- a die shows its number for less than 24 steps, or lacks `leque`, `explosao` or `buraco`;
- `leque_dado` is not parryable, or `explosao_sombra` / `buraco_negro` are;
- the directional chain does not go farther than the dash of `geral.tres`;
- the pull of the hole is equal to or faster than walking speed;
- `cargas` is below 1.
