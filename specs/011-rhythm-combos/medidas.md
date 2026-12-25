# Measurements of the 011

First delivery: Sombra and Arsenal. Taken on 2026-12-24, notebook plugged in, RTX 3050 6GB, i5-13420H.

## Places that ask "is it a `DadosPoder`?" (T020)

A signature attack is a `DadosAssinatura`, which is a `DadosPoder`. "Same" = the answer for an ability is also the right one for a signature attack. "Name" = the code only
acts on the name of one ability, so a signature attack passes by.

| Place | Decision |
|---|---|
| `combate.gd` conditions of the attack (`atingir`) | Same: a signature attack may leave a condition |
| `combate.gd` `golpear`, where it looks | Same: it is `corpo_a_corpo`, so it turns to the target like a common attack |
| `combate.gd` `marcar_arma` | **Changed**: uses `DadosAssinatura.arma`; empty leaves no mark |
| `combate.gd` `_pela_area` | Same: hits by its area, by `corpo_a_corpo` |
| `combate.gd` `_defender` | Same: 30% through the defense (FR-011) |
| `combate.gd` limit of the combo | **Changed**: a signature attack does not escape the limit (FR-009) |
| `especial.gd` `agir` | Only runs in the state of the special |
| `lutador.gd` `atravessando` | Same: used by the attack that goes through the enemy |
| `movimento.gd` `_impulso` | **Changed**: the one that goes through does not stop at the end of its push |
| `poder.gd` `repete` | Same: `cargas` is 1, answers no |
| `poder.gd` `agir` | **Changed**: goes to `Assinatura.agir` |
| `campea.gd` `aguenta`, `ronin.gd` `segurou` | Name |
| `entregadora.gd` `adianta` | Same: its warning is never shorter than that of an ability (FR-010) |
| `bot.gd` `_fotografar` | **Changed**: reach and speed of a signature attack; it always wounds |
| `bot.gd` `_fugir_do_estouro`, `bot_poderes.gd` `estouro_perto` (2) | Name |
| `poses.gd` choice of the pose of each hit | Same: several hits use `intervalo` |
| `lutador_visao.gd` `forte` | Same: the mark of the body lights up, it is an attack with the look of the fighter |
| `luta_visao.gd` announcement of the special | Only runs with the event of the special |
| `dj_visao.gd`, `invocadora_visao.gd` (2), `medica_visao.gd`, `sucateiro_visao.gd`, `entregadora_visao.gd`, `apostador_visao.gd` | Name |
| `ronin_visao.gd` sheath, trail, dark (3) | Name |
| `ronin_visao.gd` shine of the blade | Same: shines more |
| `capoeirista_visao.gd` color of the trail | Same: green |
| `elementos_visao.gd` (2), `arsenal_visao.gd` special, `campea_visao.gd` (3) | Only run in their own special or ability |

## Defense, parry and bots

| Rule | Result |
|---|---|
| Whole combo against who defends from the start | the defense holds the 10 combos of the ground of the two; common attacks take 0 |
| Parry | stops the 13 that do not come from the ground; MÃO DO CHÃO cannot be parried |
| Easy bot | no signature attack, no pause |
| Medium bot | commands without a pause only |
| Hard bot | the seven commands of each one in 5 fights |
| Common damage of the hard bot outside the command with light alone (SC-008, at least 40%) | Sombra 90%, Arsenal 83% |
| Hard bot protects itself inside the pause of the enemy | 26 of 30 (medium, that does not read it: 9) |

## Frames and response (SC-004, SC-007)

| Measure | Before | After |
|---|---|---|
| Opens in | 1.5 to 1.8 s | 1.6 s |
| Enters a fight, Sombra x Arsenal x Sombra x Arsenal | 0.7 s | 0.7 s |
| Fight of four with the two, 20 s | 60 per second, worst 19.5 ms | 60 per second, worst 22.2 ms |
| Whole walk through the game, outside loading | 0 to 1 frame above 25 ms, 0 above 50 ms | same |
| Video memory | 969 MB | 972 MB |
| Press until the new pose is drawn, median (jump, dash, parry) | 12.3, 15.4, 15.8 ms | 13.0, 13.3, 15.4 ms |

## Balance (SC-005, SC-006), only Sombra and Arsenal against all

100 fights per pair, bots with the new combos. First round of 40 fights: Sombra 51% and 52% with rounds of 31 s, Arsenal 63% at medium. Changed after it: Sombra `fator_vida` 0.78 → 0.82
and `fator_dano` 1.22 → 1.18 (still the strongest and the most fragile of all, as the user asked); Arsenal `fator_vida` 1.10 → 1.08 and `fator_dano` 0.95 → 0.93. The marks of the
card stay the same. In the bot: `PESO_CORRENTE` 16 → 26, because with the combos Sombra was using the chain less; it provokes from further away (`LONGE_PARA_PROVOCAR` 8 → 9.5,
`CAIDO_PARA_PROVOCAR` 5.5 → 8), because the enemy comes back sooner after a combo and it was losing 46% of the provocations (32% before the 011, 35% now).

| | Medium | Hard | Average round |
|---|---|---|---|
| Sombra | 52% | 55% | 33 s and 32 s |
| Arsenal | 58% | 51% | 39 s and 36 s |

- No pair beyond 70%. Sombra x Ronin looked like 27% at medium; with 300 fights it is 35%.
- Rounds got shorter (41 s on average in the 010) and a few pairs of Sombra are between 28 and 30 s, in both levels (Entregadora, Elementalista and Tinta). If the other ten make it shorter still,
  life goes up for all (R12).

## Random play

- `bagunca.gd`, 192 fights on any map and 120 in the park, with bursts of light and heavy: nothing new. "Inside the wall" for an instant in one corner of the park shows up
  in the same way in the copy from before the 011 (6 times in 120 fights before, 8 now). It is not from the combos.
- `bagunca_tela.gd`, 30 fights with drawing and sound: no script error. `percorrer.gd`: whole flow right, with COMBOS and one combo with a pause made with real clicks.

# Second delivery: the other ten (2026-12-24, night)

## Balance (SC-005, SC-006), the twelve

100 fights per pair, 66 pairs, in each level. The last touches changed only a few values, so only the pairs of the fighters that changed were run again.

| | Medium | Hard |
|---|---|---|
| Capoeirista | 57% | 49% |
| Elementalista | 57% | 45% |
| Campeã | 57% | 45% |
| Arsenal | 53% | 44% |
| Ronin | 53% | 45% |
| Sombra | 51% | 48% |
| Invocadora | 50% | 52% |
| Médica | 48% | 54% |
| Sucateiro | 46% | 51% |
| Tinta | 43% | 58% |
| DJ | 42% | 57% |
| Entregadora | 41% | 50% |

- Average round of each pair: 31 to 47 s, 38 s on average. The first round of measures had pairs of 28 s: `vida` in `dados/geral.tres` went from 1800 to 2000, for everybody (R12).
- First round, 20 fights per pair: Capoeirista 78%, DJ 23%, Ronin 35% at medium. Fixed in the attacks each level uses more, then in life and damage.
- Doubtful pairs with 300 fights: Elementalista x Entregadora 70% (medium), Ronin x DJ 70% (medium), Entregadora x Campeã 67% (hard), Capoeirista x Tinta 66% (medium), Capoeirista x Elementalista 66%
  (hard), Entregadora x Capoeirista 67% (hard), Ronin x Sombra 66% (medium), Médica x Entregadora 58% (hard). None beyond 70%, two at the limit.
- After these numbers, four attacks without a pause changed a little (Elementalista -9 and -3, Entregadora +9 and +9), because of the first pair of the list.
- Fights of four, 60 of each kind: 2x2 53% to 47%, all against all 22%, 20%, 25% and 33%, rounds of 55 and 60 s, nobody stuck or outside.

## Frames and response (SC-004, SC-007), fights of four

| Fighters | Frames | Worst in the fight | Video memory |
|---|---|---|---|
| Ronin, Campeã, Sucateiro, Elementalista | 60 per second | 24.4 ms | 934 MB |
| Tinta, Invocadora, DJ, Entregadora | 60 per second | 21.4 ms | 971 MB |
| Médica, Capoeirista, Sombra, Arsenal | 60 per second | 19.7 ms | 943 MB |

Press until the new pose is drawn, median: attack 15.8 ms, jump 12.7, dash 16.1, parry 15.9.

## Checklist

- [X] The 70 attacks seen in pictures at four moments each, from the side: `docs/capturas/011/*_combos.jpg`
- [X] 84 sounds, one per attack; the strongest instant measured against the hit, and the old sounds came out identical
- [X] 1,048 tests, `percorrer.gd` whole flow right 3 times in a row, `bagunca.gd` 144 fights and `bagunca_tela.gd` 24 fights without a script error, `maratona.gd` without leftovers
- [ ] The sounds heard by a person
- [ ] The user plays with the twelve (SC-002, SC-003, SC-009, SC-010)
