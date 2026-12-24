# Measurements of the 010

Taken on 2026-12-24, notebook plugged in, RTX 3050 6GB, i5-13420H.

## Parry per round (SC-005)

20 fights per level, bot against bot.

| Level | Successes, both together | Successes, side that defends | Attempts |
|---|---|---|---|
| Easy | 0.95 | 0 | 0 |
| Medium | 1.94 | 0.78 | 2.12 |
| Hard | 2.58 | 1.98 | 5.02 |

The other side of the fight accounts for the rest of the successes. Average medium round: 41.0 s, none decided by the clock.

## Only defending (SC-007)

`Ctrl` held the whole fight against the medium bot with the same fighter, 5 fights for each of the twelve: **60 defeats in 60**, 120 rounds in 120. The rounds last until the
clock runs out (90 s), except against Campeã (49 s) and Capoeirista (55 s), who have attacks that the defense does not stop.

## Reaction and frames (SC-008)

| Measure | Result |
|---|---|
| Key of the parry until the new pose is drawn | median 15.6 ms, worst 18.6 ms |
| Four fighters, whole walk through the game | 60 per second, 0 late frames, 0 above 50 ms outside the loading screen |

## Balance (SC-006)

100 fights per pair, 6,600 per level. After the new parry, three fighters left the target at hard, so only their general damage changed: Tinta 1.04 to 0.98, Médica 0.92 to
0.87, Ronin 1.12 to 1.17. The pairs with them were then measured again at both levels; the others keep the first measurement.

| Fighter | Medium before the adjustment | Medium | Hard before the adjustment | Hard |
|---|---|---|---|---|
| Elementalista | 53% | 54% | 42% | 44% |
| Tinta | 55% | 43% | **67%** | 59% |
| Arsenal | 53% | 55% | 48% | 50% |
| Sombra | 47% | 47% | 48% | 49% |
| Invocadora | 51% | 54% | 44% | 46% |
| DJ | 44% | 46% | 49% | 52% |
| Ronin | 48% | 57% | **37%** | 46% |
| Campeã | 46% | 46% | 46% | 48% |
| Entregadora | 48% | 49% | 52% | 51% |
| Médica | 51% | 45% | **65%** | 54% |
| Sucateiro | 44% | 46% | 48% | 50% |
| Capoeirista | 60% | 59% | 53% | 52% |

All between 43% and 59%. The widest pairs, with 300 fights: Elementalista x Entregadora 68% and Capoeirista x DJ 67% at medium, Tinta x Sombra 67% at hard. With 100
fights, Campeã x Ronin at hard gave 30% x 70%.

## Whole path

`ferramentas/percorrer.gd` goes from the first screen to the rematch with fake keys, now with G and F too: everything right.

## Tests rewritten because the rule changed

| File | What it described before |
|---|---|
| `testes/regras/test_parry.gd` | parry by tapping the defense, 8 steps, lockout |
| `testes/regras/test_defesa.gd` | every defended hit took 20% |
| `testes/regras/test_parry_poderes.gd` | parry of projectiles by tapping the defense |
| `testes/bot/test_bot_parry.gd` | bot taking the "perfect defense" |
| `testes/apoio/ajuda.gd` | new helper `AjudaLuta.aparar` and new values |
| `test_apostador`, `test_dados_sombra`, `test_buraco_negro`, `test_elementos`, `test_ronin`, `test_invocadora`, `test_entregadora`, `test_medica`, `test_sucateiro`, `test_campea`, `test_capoeirista`, `test_dados` in `testes/regras/` | loose cases that used the old parry or the 20% |
| `testes/entrada/test_leitor.gd`, `testes/visao/test_painel.gd` | keys, hints and life bar |

New: `testes/visao/test_parry_visao.gd`. The recorded fights were recorded again on purpose. Whole suite: 919 of 919.

## The user

Played and approved on 2026-12-24 (SC-009). The attempts of SC-002 and the pictures of SC-003 were not counted one by one.
