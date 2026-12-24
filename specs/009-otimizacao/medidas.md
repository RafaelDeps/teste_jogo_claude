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

## Models today (SC-004)

Fighters with weapons: 60-71 thousand triangles. None within the limit. See `ferramentas/contar_triangulos.py`.

## User check of delivery 1 (T027), 2026-12-24

Played for a while on the notebook (less than the planned 15 minutes) and approved: "melhorou muito"; before, the fans went off just by
opening a duel. No visible difference in the look. The 15-minute session stays in T049.
