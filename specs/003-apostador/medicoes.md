# Measurements: O Apostador

## Stage 0 (T002), 2026-12-23

300 fights per old pair, medium bots, raw matches in [base/torneio.txt](base/torneio.txt). Two runs identical.
Elementos 48 x 52 Tinta, Elementos 43 x 57 Arsenal, Tinta 48 x 52 Arsenal.

## Stage 1: chain (T016), 2026-12-23

- Suite: 244 of 244.
- Tournament of the old pairs: identical to the base.
- Capture: [corrente.png](../../docs/capturas/apostador/corrente.png), at 60 steps per second. He still wears Elementos'
  body.
- Shared camera changed: it opens faster and leaves more room above. In the upward pull the head reached 1.28 of the
  half screen (out of view); now it stays under 0.95. This applies to every fighter; no rule changed.
- Sound generated and checked for level and clicks by the test; nobody has listened to it yet.
- First play by the user: could not make the sideways chain. Simulated keys showed that dash and jump in the same step
  lost the jump, and that a jump slightly before the dash went up. Now both presses count, and a dash up to 6 steps
  after the jump turns the chain (`troca`).
- **GATE T017**: approved by the user on 2026-12-23, after the sideways fix ("Saiu, aprovo").

## Stage 2: cards and slash (T027), 2026-12-23

- Suite: 257 of 257.
- Tournament of the old pairs: identical to the base.
- 48 fights between easy bots with him in one corner: both powers used in every pairing (cards 600, slash 384), no error.
- One parry returns the whole fan. Before, the side cards arrived 2 steps later and still hit whoever had already parried.
- Captures: [cartas_e_corte.png](../../docs/capturas/apostador/cartas_e_corte.png),
  [cartas_e_corte_parry.png](../../docs/capturas/apostador/cartas_e_corte_parry.png).
- Keys for now are Q (cards) and E (slash). They move to E and R when the dice take Q in stage 3.
- Three new sounds generated and checked for level and clicks; nobody has listened to them yet.
- **GATE T028**: approved by the user on 2026-12-23 ("aprovado"), after playing the finished fighter with the changes.

## Stage 3: dice (T048), 2026-12-23

- Suite: 290 of 290. Tournament of the old pairs: identical to the base.
- Captures: [dado_arremesso.png](../../docs/capturas/apostador/dado_arremesso.png),
  [dados_1_a_3.png](../../docs/capturas/apostador/dados_1_a_3.png),
  [dados_4_a_6.png](../../docs/capturas/apostador/dados_4_a_6.png). Number and warning readable at 960x540.
- Six new sounds checked for level and clicks; nobody has listened to them yet.
- **GATE T049**: approved by the user on 2026-12-23 ("aprovado"), after playing the finished fighter with the changes.

## Stage 4: steal (T057), 2026-12-23

- Suite: 302 of 302. Tournament of the old pairs: identical to the base.
- Capture against the four specials: [roubo.png](../../docs/capturas/apostador/roubo.png).
- **GATE T058**: approved by the user on 2026-12-23 ("aprovado"), after playing the finished fighter with the changes.

## Stage 5: presence (T065), 2026-12-23

- Suite: 312 of 312. Tournament of the old pairs: identical to the base.
- Bots with him use the chain, the three powers and the special against each fighter.
- Captures: [modelo.png](../../docs/capturas/apostador/modelo.png), [cenas.png](../../docs/capturas/apostador/cenas.png),
  [escolha.png](../../docs/capturas/apostador/escolha.png), [silhuetas.png](../../docs/capturas/apostador/silhuetas.png).
- First mask read as a rabbit; ears made short and wide and the snout longer. Flame of the explosion changed from a
  smooth column to spikes.

## Polish (T066 to T071), 2026-12-23

- **Balance**, 300 fights per pair, medium bots (margin 6): Apostador 62% against Elementos (2 points over the goal),
  40% against Tinta, 48% against Arsenal. The first run gave 63%, 37% and 38%: the bot crossed the arena with the chain
  too often and was hit on landing, so it now does that less and only from far (`PESO_CORRENTE` in jogo/bot/bot.gd).
  This changes the bot, not the fighter; no number in dados/ changed. Trials with 100 fights per pair, all
  worse: shorter steal gesture (50, 38, 36) and stronger cards and slash (65, 39, 46).
  Against Elementos he steals the strongest special for bots, about 470 damage per round against 240 from Tinta's.
- **Old pairs**: 900 fights identical to the base.
- **Suite**: 312 of 312.
- **Frames at 1920x1080, RTX 3050 Laptop**: stress against Elementos 99% within 11.4 ms; stress against himself, with
  rounds of six 4s and six 6s, 99% within 11.9 ms; full match against Tinta 99% within 7.7 ms, 12 of 33628 frames over
  16.7 ms, 3 of them while loading.
- **Marathon**: 7, 8 and 8 matches against Elementos, Tinta and Arsenal, 4 against himself: node count constant, no orphan.
- **Quickstart**: automatic parts covered by the suite and by ferramentas/percorrer.gd. That walk failed at times on
  "Shift dashes" because the hard bot had just hit the player; the same happens on the commit before him. The walk now
  waits until the fighter is free.
- **Not checked by a person**: feel, sounds, and the four gates pending at that point.
- **GATE T072**: fighter approved by the user on 2026-12-23. Still open: the sounds, since the user played without
  headphones, and SC-007 (saying what each number does without looking).

## Changes after the user's first fights (T073 to T078), 2026-12-23

The user liked him a lot and asked for three changes: dice during any attack or power, powers that go to the opponent in
any direction (his slash and the other fighters' similar ones), and a human metal mask instead of an animal one.

- **Suite**: 323 of 323.
- **Balance**, 300 fights per pair, medium bots (margin 6), all inside 40 to 60%: Elementos 54 x 46 Tinta, Elementos
  48 x 52 Arsenal, Tinta 41 x 59 Arsenal, Elementos 43 x 57 Apostador, Tinta 50 x 50 Apostador, Arsenal 47 x 53 Apostador.
  With the new aim alone, three pairs left the goal (Tinta 36 x 64 Arsenal, Apostador 75% and 61% against Elementos and
  Tinta), so damage changed: fire 60 to 85, water 40 to 60, Elementos' special 280 to 240, shotgun 110 to 85, Arsenal's
  special 215 to 205; for him, cards 76, slash 68, die heal 60. The bot uses the chain more (`PESO_CORRENTE` 16).
- **New base**: base/torneio.txt now holds these 1800 fights. The old one no longer applies, since aim changes every pair.
- **Frames at 1920x1080, RTX 3050 Laptop**, stress: 99% within 13.9 ms against himself and 11.6 ms against Elementos,
  1 frame over 16.7 ms in each. The new mask took the model from about 18 to 39 thousand vertices.
- **Walk through the whole game**: right 3 times out of 3. It fails with `--fixed-fps`, which it was not made for.
- **Captures**: [mira.png](../../docs/capturas/apostador/mira.png), [modelo.png](../../docs/capturas/apostador/modelo.png).
- **Approved by the user** on 2026-12-23, except the sounds, not heard yet. spec.md updated at the user's request.

## New 3D model in the game (T079 to T084), 2026-12-23

Same rules, powers and hit areas; only the body changed. Hero proportions, one mesh, 65 bones, baked textures (2048), about
61 thousand triangles. The first model is kept in arte/modelos/lutadores/guardados/.

- **Suite**: 336 of 336, 13 of them new, for the body (testes/visao/test_corpo_ossos.gd). Two of the new ones
  were seen failing before their fix: pieces that followed the wrong bone, and a leg passing through the coat.
- **Frames at 1920x1080, RTX 3050 Laptop**, stress: 99% within 13.1 ms against himself, none over 16.7 ms; 99% within
  10.6 ms against Elementos, 1 of 2196 over. The first model took 13.9 and 11.6 ms.
- **Walk through the whole game**: right, once.
- **Captures**: all in docs/capturas/apostador/ taken again; poses.png is new.
- **Approved by the user** on 2026-12-23: the still model's style, then the model moving in a fight.
- **Known**: from very close, small dark dashes from the outline show on the mask's brow; not seen at game distance.
