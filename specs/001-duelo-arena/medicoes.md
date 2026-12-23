# Medições: Duelo na Arena

## 2026-12-22, luta crua (T050)

RTX 3050 6 GB, tela cheia 1920x1080, tela de 144 Hz, bonecos e arena provisórios.
Ferramenta: `ferramentas/medir_quadros.gd`.

| Medida | Mediana | 99% | Pior | Meta |
|---|---|---|---|---|
| Quadro, luta normal (15 s) | 3,2 ms | 5,6 ms | 22,1 ms | 99% até 16,7 ms |
| Quadro, estresse (15 s) | 3,4 ms | 7,0 ms | 19,6 ms | 99% até 16,7 ms |
| Reação ao golpe | 16,0 ms | 24,5 ms | 24,5 ms | até 50 ms |
| Reação ao pulo | 12,0 ms | 18,6 ms | 18,6 ms | até 50 ms |
| Reação ao dash | 18,2 ms | 25,9 ms | 25,9 ms | até 50 ms |

- 1 quadro passou de 16,7 ms em cada partida medida (de 4472 e de 4091).
- São 8 medidas por ação. A reação vai do aperto simulado até a pose nova ser desenhada: não conta o
  atraso do teclado, do controle nem da própria tela.
- O estresse repete impactos fortes sem parar. Os especiais ainda não existem; repetir quando entrarem.

Round entre bots médios (SC-005, meta de 30 a 75 s): média de 38,6 s em 48 rounds, de 21,4 a 55,7 s.

## Porta da sensação (T051)

2026-12-22: o usuário jogou a luta crua e aprovou ("cara ta muito legal"), sem pedir ajustes. O número de
partidas jogadas não foi informado.

## 2026-12-22, final arena and screens (T056)

Fullscreen 1080p, vsync off, screen locked, new arena with outline, shadows and see-through walls.

| Measure | Median | 99% | Worst | Over 16.7 ms |
|---|---|---|---|---|
| Frame, normal fight (15 s) | 3.5 ms | 5.0 ms | 15.7 ms | 0 of 4189 |
| Frame, stress (15 s) | 3.8 ms | 7.2 ms | 11.4 ms | 0 of 3708 |

T057 (user confirms the whole story): **pending**, work continues with the user's permission for this night only.

## História 2: Elementos (2026-12-22)

Janela de 1920x1080, sem sincronia, depois de 2 s de aquecimento.

| Modo | Mediana | 99% | Pior | Acima de 16,7 ms |
|---|---|---|---|---|
| Luta entre bots | 3,81 ms | 6,69 ms | 8,22 ms | 0 de 3759 |
| Estresse, os dois com especial cheio e sem recarga | 4,50 ms | 7,79 ms | 10,54 ms | 0 de 3143 |

Capturas em docs/capturas/us2. T074 (o usuário jogar e aprovar) está pendente.

## Stories 3 and 4: Tinta and Arsenal (2026-12-22)

Fullscreen 1920x1080, vsync off, 15 s after a 2 s warm-up.

| Mode | Median | 99% | Worst | Over 16.7 ms |
|---|---|---|---|---|
| Fight, Tinta x Arsenal | 3.76 ms | 6.33 ms | 12.93 ms | 0 of 3774 |
| Stress, Tinta x Tinta, floor kept at 40 puddles | 4.59 ms | 7.62 ms | 9.82 ms | 0 of 3132 |
| Stress, Arsenal x Tinta | 4.38 ms | 7.61 ms | 11.31 ms | 0 of 3215 |

Input to new pose: attack 16.9 ms worst, jump 21.7 ms, dash 19.7 ms (8 samples each, goal 50 ms).

Bot tournament, `ferramentas/torneio.sh 300`, medium bots, 300 fights per matchup (±6 points):

| Matchup | Wins | Mean round |
|---|---|---|
| Elementos x Tinta | 51% x 49% | 34.6 s |
| Elementos x Arsenal | 47% x 53% | 35.7 s |
| Tinta x Arsenal | 42% x 58% | 37.8 s |

All within the goals (at most 60%, 30 to 75 s). Arsenal started at 70% and was toned down: shotgun, hammer,
turret and special damage, hammer cooldown. Dive damage went up. These numbers come from bots, not people.

Captures: docs/capturas/us3, us4 and telas. T086 and T096 (user plays and approves) are **pending**.

## Story 5 and full matches (2026-12-22)

One whole match per matchup with entrance and final blow, fullscreen 1920x1080, vsync off:

| Matchup | Median | 99% | Over 16.7 ms |
|---|---|---|---|
| Elementos x Tinta | 3.79 ms | 6.03 ms | 3 of 35920 |
| Elementos x Arsenal | 3.74 ms | 5.78 ms | 3 of 35331 |
| Tinta x Arsenal | 3.77 ms | 5.80 ms | 2 of 33434 |

The slow frames were timed only in the last match: 123 ms on the first frame and 18 ms on the 8th, both while the
scene loads, before the entrance starts moving. The first two matches had similar worst frames (113 and 118 ms).

Bot tournament again after bots learned to taunt (300 fights per matchup, ±6 points): Elementos 48% x 52% Tinta,
Elementos 43% x 57% Arsenal, Tinta 48% x 52% Arsenal; mean rounds of 34.7, 36.2 and 37.8 s. Goals still met.

Every edge case in spec.md has a test. New one found: controller lost during the entrance (test_show.gd).

**Pending, needs people**: silhouettes shown to outsiders (SC-007, image in docs/capturas/us5/silhuetas.png),
first-time player (SC-004), sound and music by ear, physical controller, and gates T057, T074, T086, T096, T109.

Quickstart walked with simulated keys and mouse by `ferramentas/percorrer.gd` (19 checks, 22 s): title, difficulty,
music, both picks, entrance and skip, jump, dash, pause, two rounds, slow motion, end menu, rematch in 1.1 s. All ok.
The parts about feel, sound and outsiders still need people.

Back-to-back matches in the full scene (`ferramentas/maratona.gd`, 6 matchups, 28 matches): node count identical after
every match, 0 orphans, no errors. The first run exposed a rare "Invalid polygon data": the far-enemy arrow was drawn
at a point behind the camera. Fixed, with tests in testes/visao/test_painel.gd.

Wall art finished on 2026-12-23: six graffiti on eight panels (testes/visao/test_muro.gd). Stress scene, with five,
Arsenal x Tinta: median 4.74 ms, 99% 7.92 ms, worst 10.19 ms, 0 of 3020 over 16.7 ms. Suite: 220 of 220.
