# Measurements

Reference laptop, plugged in, 1080p screen at 144 Hz, 2026-12-24. Tools: `ferramentas/passeio.gd`, `ferramentas/energia.gd`,
`ferramentas/medir_quadros.gd`, `ferramentas/contar_triangulos.py`. "Before" is commit d169086.

## Energy (SC-002)

| Scene | Before | After limit and sky (US1) | Difference |
|---|---|---|---|
| Opening screen | 48.9 W | 17.5 W | -64% |
| Selection | 58.0 W | 16.9 W | -71% |
| Duel, park | 59.6 W | 22.4 W | **-62%** (asked: -40%) |
| Fight of 4, park | 59.5 W | 22.1 W | **-63%** (asked: -30%) |
| Four copies of the heaviest | 59.3 W | 24.7 W | -58% |
| Duel, coliseum | 56.9 W | 19.7 W | -65% |
| Duel, city roofs | 59.3 W | 22.6 W | -62% |
| Duel, Japanese roofs | 59.7 W | 21.1 W | -65% |
| Duel, drive-in | 59.8 W | 22.2 W | -63% |
| Duel, port | 59.8 W | 24.8 W | -59% |

After delivery 1 complete (US1 and US2): opening screen 19.2 W, selection 17.7 W, park duel 22.5 W (-62%), fight of 4 23.5 W (-61%).

Chip temperature: 65-71 C before; after, 54-56 C in short runs from a rested computer, but 66-67 C after 45 minutes of tests in a row. So
the energy gain is proved and the temperature gain is not. The noise is judged by the user (SC-007). Processor in the park duel: 100-106% of one core before, 52% after.

Gain of each change alone, park duel (from the plan): limit 59.7 to 52.4 W; light sky on top of it, 21.4 W.

## Reaction with the limit (FR-007)

| Move | Before, worst | After, worst |
|---|---|---|
| Attack | 21.5 ms | 17.8 ms |
| Jump | 21.6 ms | 17.7 ms |
| Dash | 22.8 ms | 19.4 ms |

It counts until the frame is handed to the screen. 8 presses of each.

## Rhythm (FR-002)

60.3 frames and 60.5 steps of the rules per second; one step per frame in 299 of 302 frames. Computer held at 40 frames: the fight keeps
60 steps per second. Window minimized: 60 frames, never more.

## Hitches (SC-003), causes and proof

| Moment | Before | After | Cause | What solved it |
|---|---|---|---|---|
| Opening | 2.9 s frozen | 1.5 s of moving loading screen | everything read at once | store and loading screen |
| Opening to selection | 254 ms | 22 ms | fighters read again; first drawing | store; selection drawn once under the curtain |
| Passing over the 8 newer fighters | 273-346 ms | 19 ms | paintings in a slow format | format; store |
| Confirming | 356 ms | 17 ms | the same | the same |
| Looking at a map | 57 ms | 17 ms | photo in a slow format | the same |
| Entering the fight | 2,463 ms | 0.7 s of loading screen | fighters, map, 250 effects at once | store; curtain; effects built a few per frame |
| Entrance | 37 ms | 22 ms | first drawing | drawn under the curtain |
| Fight to selection | not measured | 20 ms | old scene undone in the same frame | `Troca` undoes it later |
| Selection to opening | not measured | 18 ms | the fight behind it built again | the same fight is kept |

Ten full matches, twelve fighters, six maps, the last one with 4 fighters: about 29 minutes, 4 late frames (25.1, 25.3, 26.3 and 27.8 ms;
0.14 per minute, allowed: 1), none above 50 ms. The first nine came from one run, cut by the clock of the tool in the tenth, which was then
played on its own. The 4 late frames have no event of the fight in them; the cause was not found.
Seconds with 61 frames at most in the measured walks (SC-001). Video memory: 1,040 MB, so everything stays in it.

Loading (SC-005): opening 1.5 s, before a fight 0.7 s. New computer or update: 47 s, and in it the bar still stops for up to 4 s at a time,
because the driver holds the drawing while it prepares the heaviest pieces. After that, one late frame of 37 ms in the first fight.

## Models before delivery 3 (SC-004)

Fighters with weapons: 60-71 thousand triangles, none within the limit. What they became is in "Models (delivery 3)", below.

## User check of delivery 1 (T027), 2026-12-24

Played for a while on the notebook (less than the planned 15 minutes) and approved: "melhorou muito"; before, the fans went off just by
opening a duel. No visible difference in the look. The 15-minute session stays in T049.

## Code (delivery 2, T028 to T032), 2026-12-24

Tool: `ferramentas/medir_partes.gd`, the same fight of 4 (Elementalista, Médica, Tinta, Sombra, park), with a window. Milliseconds of our code
per frame.

| Piece | Before | After | What changed |
|---|---|---|---|
| Cloth, hair and cords | 2.29 | 1.28 | what is common to the whole body is worked out once; strips far from the legs skip the push |
| Fight panel, drawing and checking | 1.17 | 0.52 | one piece per thing that changes; the rest is not drawn again |
| Poses to bones | 0.64 | 0.35 | bone numbers and distances looked up once |
| Powers | 0.57 | 0.22 | only the kits of who is in the fight |
| Shards and rings | 0.26 | 0.17 | the stored ones leave earlier |
| Total | 6.56 | 4.32 | **-34%** |

Processor of the whole game, measured one after the other on the free machine: duel 52% to 42% of one core, fight of 4 62% to 49%. Graphics
energy the same (21.3 and 21.5 W; 21.8 and 22.5 W), as expected: this part does not touch the drawing of the world.

Same result as before: 184,500 bone positions of the twelve fighters differ by rounding only (the one strip that differed for a tenth of a second also
differs in the old code when gravity changes by 0.001%); 140 pictures of the panel identical. Suite: 875 tests passing, recorded matches equal.
Walk: 0 late frames.

Tried and undone: working out the camera distance with fewer repeated steps (0.246 to 0.247 ms). What is left in `jogo/visao/` is worth less than
0.1 ms per change, so it stops here. The walk with `todos` is done once, at the end of delivery 3.

## Models (delivery 3, T034 to T045), 2026-12-24

| Model | Before | After | Limit |
|---|---|---|---|
| Twelve fighters, with weapons | 60-71 thousand each | 31.5-31.9 thousand each | 32 |
| Weapons of a fighter | not counted apart | 3.9 thousand at most | 4 |
| Beasts, whole file | 77 thousand | 39.7 thousand | 40 |
| Park | 39 thousand | 25.0 thousand | 25 |
| Drive-in | 33 thousand | 22.8 thousand | 25 |
| Port | 31 thousand | 23.1 thousand | 25 |
| Japanese roofs | 30 thousand | 23.8 thousand | 25 |

Files: fighters 53.6 to 29.7 MB, beasts 2.2 to 1.3 MB, maps 10.0 to 7.5 MB. The limits are now a test (`testes/visao/test_peso.gd`).

Energy and processor, delivery 1 against deliveries 2 and 3 together, one after the other on the same machine:

| Scene | Before | After | Processor, one core |
|---|---|---|---|
| Opening screen | 20.3 W | 17.5 W | 41% to 34% |
| Selection | 17.0 W | 16.5 W | 33% to 30% |
| Duel, park | 21.9 W | 19.3 W | 53% to 44% |
| Fight of 4, park | 22.5 W | 21.1 W | 62% to 52% |
| Four copies of the heaviest | not measured again | 21.9 W | 51% |

One run of 9 seconds each: differences of 1 or 2 W are close to the noise between runs. The large gain came from delivery 1.

Look: every fighter compared before and after in full body, back, fight distance, face and 5 poses; each map from 40 places; the beasts
from the front and back. No holes. Up close, hats, hoods and round pieces are slightly more angular, and the park tent has wider stripes. Faces were not
cut. Sheets in `docs/capturas/009/`. Floors and walls of the maps did not change.

One defect found by the tests and fixed: with fewer points, the skin under the arm of Tinta came apart from the vest by up to 5.6 cm when the arm goes up.

Suite: 895 tests passing.

Ten full matches again (`passeio.gd -- todos`), twelve fighters, six maps, 26.3 minutes outside the loading screens: 5 late frames (26.6, 34.9,
37.2, 40.6 and 41.5 ms; 0.19 per minute, allowed: 1), none above 50 ms, at most 61 frames in a second. Four of the five came together, within
0.2 s, in the drive-in; no event of the fight in them. The same match played again had one late frame of 25.6 ms, at another moment, so it does not repeat and
the cause was not found. Opening 1.5 s, before a fight 0.7 s; video memory 984 MB (was 1,040).

Reaction, worst of 8: attack 18.4 ms, jump 17.7 ms, dash 19.0 ms (allowed: 50).

Not done again here: the walk of a new computer (`frio`), because the way of loading did not change.

## User check of deliveries 2 and 3 (T046), 2026-12-24

Opened the game with the new models and allowed the commit and push, with no model refused. Asked afterwards about the
fans while playing: "Ficou boa" (T049, SC-007). They did not say for how long they played, and reported no hitches.
