# Research: Lighter and Smoother Game

Measured on 2026-12-24 on the reference laptop (RTX 3050 6 GB, i5-13420H, 1080p, 144 Hz screen, plugged in, system in power saving mode).
One run of each unless said otherwise. A script walked the game like a player: opening, selection, every fighter, every map, entrance,
fight. Duel: Capoeirista x Sucateiro. Fight of 4: plus Campea and DJ. Map: park.

## Where the hitches come from

| Moment | Longest frame today | With R2 and R3 tried on a copy | Everything loaded first (R4) |
|---|---|---|---|
| Opening screen | 2,729 ms | 540 ms | loading screen |
| Entering the selection | 261 ms | 236 ms | 111 ms |
| Moving over one of the 8 newer fighters | 271-348 ms | 29-45 ms | under 25 ms |
| Moving over one of the 4 older fighters | 8-52 ms | up to 50 ms | under 25 ms |
| Moving over a map | 35-59 ms | under 25 ms | under 25 ms |
| Entering the fight | 2,520 ms | 309 ms | 127 ms |
| Entrance of the fighters | 82 ms | 29 ms | 30 ms |
| Rest of the fight | 19 ms | 18 ms | 18 ms |

This matches what the user described: menus and the start of the fight.

With empty shader caches (a new computer, or after a driver or game update), on the copy with R2 and R3: 9.5 s to open, 6.8 s to enter
the first fight, then frames of 158 ms in the entrance and 150 ms in the first seconds.

## Where the energy goes

| Scene | Today | 60 fps limit only | Limit and light sky (R1 + R2) |
|---|---|---|---|
| Opening screen, power of the graphics chip | 49 W | 20 W | not measured |
| Duel | 59.7 W | 52.4 W | **21.4 W (-64%)** |
| Fight of 4 | 59.5 W | 53.1 W | **23.8 W (-60%)** |
| Processor in a duel, share of one core | 113% | not measured | 53% (with everything loaded) |

Graphics time per frame, fight of 4 in the park, stopped (7.56 ms in all; each line is what is saved by turning that thing off):

| Thing | Saves |
|---|---|
| Sky recalculated every frame | 3.18 ms |
| The whole map model | 2.23 ms |
| Shadows of the sun | 1.27 ms |
| Dark lines of the scenery | 1.09 ms |
| All four fighters | 0.98 ms |
| Glow | 0.71 ms |
| Lamps | 0.54 ms |
| Half of the triangles on screen (1.25 to 0.59 million) | 0.24 ms |

## R1 - Frame limit

**Decision**: the engine limit of 60 frames, set in the project, with vertical sync kept on.

**Rationale**: measured 60.0 to 60.2 frames per second, 99% of the frames within 17.8 ms, and exactly one step of the rules in each of
481 frames. On a 144 Hz screen each frame stays for 2 or 3 refreshes, so it can be up to 7 ms off. That cannot be avoided at 60.

**Alternatives**: 48 or 72 frames divide 144 evenly, but one is under the 60 of the constitution and the other above what the user asked.
Turning vertical sync off tears the image. Changing the refresh rate of the screen: the system offers no 60 Hz mode here.

## R2 - Sky

**Decision**: change how the sky is processed from "quality" to "incremental" in the coliseum and in the maps.

**Rationale**: the game recalculates the light coming from the sky every frame, and no scene uses it: ambient light is a fixed color and
reflections are off. It is the largest single cost. The sky on screen is drawn apart and does not change.

**Alternatives**: replacing the sky by a picture would save little more and would freeze what moves in it.

## R3 - Paintings of the fighters

**Decision**: import the 16 paintings of the 8 newer fighters like those of the first 4: compressed for the graphics chip, high quality,
with smaller versions for distance. The same for map photos and other large pictures used in 3D or shown in the menus.

**Rationale**: they were left in the default format, which has to be unpacked in the processor: about 300 ms per fighter against 9 ms
after the change. They also take four times the video memory. The smaller versions reduce the flicker at distance.

**Alternatives**: loading in the background keeps the fighter late by 300 ms at every card.

**Care**: it changes the pictures slightly. Compare before and after up close; the first four fighters already use it and were approved.

## R4 - Loading screens

**Decision**: a store that keeps every model, painting, sound, map and data file in memory from the opening on. Two screens: one at
the opening and one before the fight. The one before the fight builds the scene and draws once, under the cover, every effect of the
chosen fighters.

**Correction during the work**: once R5 has drawn everything on that computer, drawing the effects again before each fight changed nothing
(worst frame 18 ms with and without) and cost 3 seconds. The screen before the fight only builds the scene.

**Rationale**: today each fighter is thrown away when the player moves to the next one and read again when they come back. Reading
everything took 0.5 s on the copy (494 files, after R3) and all twelve fighters then changed without one late frame.

**Alternatives**: loading only the neighbors of the current card is more complex and unnecessary at this size.

## R5 - First opening after installing or updating

**Decision**: draw everything once during the opening loading screen, and remember it, by game version and graphics driver, so that it
does not happen again. The screen says it is only the first time.

**Rationale**: the graphics chip has to prepare each drawing program once per machine. If it is not done here, it happens in the first
fights, as measured. One map and one pair took 6.8 s, so all of them **will probably pass the 10 seconds of SC-005**. To be measured.

**Accepted by the user** on 2026-12-24: the opening may take longer whenever this is necessary.

**Alternatives**: preparing each map in the loading screen before its first fight spreads the wait, but passes the 5 seconds there.

## R6 - Code

**Decision**: measure again after R1 to R4 and only then change code, starting with the largest: the fight panel, redrawn whole every
frame (about 0.5 ms), the cloth (0.2 ms per fighter) and the effects (0.3 ms). Then the building of the selection screen, in pieces, so
that it fits in 50 ms.

**Rationale**: the whole scene costs 1.4 ms and the rules with 4 bots 0.6 ms, in a frame of 16.7 ms. FR-005 asks for a measured gain.

## R7 - Polygons

**Decision**: do it, as the user asked, last, and show these numbers to them before starting.

**Rationale**: fighters go from 54-64 thousand to at most 32 thousand, weapons included. But halving the triangles on screen saved
0.24 of 7.56 ms, and no energy that could be told apart from noise (19.4 W without, 20.1 W with). The engine already swaps to lighter
versions at distance. It neither cools the laptop nor removes hitches by itself. It does make the files smaller and helps weaker
computers.

**How**: the body workshop already has the step that reduces the dense sculpture (`leve.py`), with a part of the budget reserved for
the face. Lower the budget of the rest, keep the face, and bake the relief again from the same dense sculpture, so that lost detail
comes back as painting.

**Alternatives**: automatic reduction of the final model is faster but breaks seams, cloth bones and thin parts.

## R8 - Not doing

- Fewer or simpler shadows: the difference in energy (21.4 to 19.4 W, one run) is too small to risk the look.
- Lower resolution, quality menu, removing effects: out of scope in the spec.

## Found on the way

- The tool that measures the reaction time (`ferramentas/medir_quadros.gd resposta`) broke with the new bodies: it looks for a part that
  no longer exists. It has to be fixed first, because FR-007 depends on it. **The reaction with the limit was not measured.**
