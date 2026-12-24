# Feature Specification: Lighter and Smoother Game

**Feature Branch**: `001-duelo-arena` (the project works on a single branch)

**Created**: 2026-12-24

**Status**: Done, accepted by the user on 2026-12-24

**Input**: User description: "otimização do jogo, atualmente o jogo ao rodar usa muito do notebook, ao ponto que o notebook liga todas as
suas ventoinhas parecendo que é um avião decolando, além disso o jogo dá umas engasgadas, vamos limitar o jogo para até 60 fps
apenas, junto disso deverá ser feito otimizações no código, e nos modelos do jogo diminuindo os seus números de polígonos"

## Where it stands today

Read from the project on 2026-12-24. The heat, the noise and the hitches were reported by the user and not measured yet.

- There is no frame limit. The reference screen refreshes 144 times per second, so the game tries to draw up to 144 frames.
- Fights with 4 fighters took a median of about 8 ms per frame at 1080p in earlier measurements, with no frame above 16.7 ms on five
  maps. Those were fights already running, and the hitches come before that: in the menus and in the first seconds of a fight.
- Each of the twelve fighters has 54 to 64 thousand triangles. The beasts file has 77 thousand, the maps 16 to 39 thousand.

## Clarifications

### Session 2026-12-24

- Q: When does the game hitch the most? → A: A lot in the menus and everything else before the fight, and in the first seconds of it.
- Q: Is a loading screen acceptable in exchange for no hitches? → A: Yes, one when the game opens and one before the fight; never one at
  each menu.
- Q: How much visual difference is acceptable in the lighter fighters? → A: None in the fight; up close, in the selection screen, a small
  detail may change, except in the face.
- Q: How does the user approve the lighter fighters? → A: They approve the first one, the other eleven follow the same recipe and they
  check all together at the end. The cut starts with details that are hardly seen and make little difference.
- Q: May the opening pass 10 seconds when the graphics chip has to prepare the effects, on a new computer or after an update? → A: Yes,
  whenever it is necessary.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - The laptop stays calm (Priority: P1)

The player opens the game and fights for a while, and the laptop does not sound like a plane taking off. The game draws at most 60
frames per second everywhere: opening, menus, selection, fight and end of match.

**Why this priority**: it is the first complaint, it gets in the way of every session, and the limit alone already helps.

**Independent Test**: play the same fight before and after for 15 minutes; compare frames drawn, energy used by the graphics chip and
noise.

**Acceptance Scenarios**:

1. **Given** a screen faster than 60 Hz, **When** any screen of the game is open, **Then** no more than 60 frames per second are drawn.
2. **Given** the player is stopped in a menu, **When** nothing important moves, **Then** the laptop works less than it does in a fight.
3. **Given** a 15 minute session of duels, **When** it ends, **Then** the user says the fans no longer bother them.

---

### User Story 2 - No hitches from the opening to the end of the fight (Priority: P1)

The player goes through the opening, the menus, the selection of fighters and map and the start of the fight without freezes. That is
where the user sees most of them today. The rest of the fight stays smooth too: not when a power is used for the first time, not when a
special starts, not when the round changes.

**Why this priority**: the menus are the first thing the player sees, and in the fight a hitch in the middle of a parry loses the parry.

**Independent Test**: open the game, go through every screen, choose fighters and map and play full matches; count the late frames and
what was happening in each one.

**Acceptance Scenarios**:

1. **Given** a freshly opened game, **When** the player walks through the menus and moves over every fighter and map in the selection,
   **Then** there is no visible freeze.
2. **Given** a match just chosen, **When** the entrance plays and the first seconds of the fight run, **Then** there is no visible freeze.
3. **Given** a freshly opened game, **When** each power and special is used for the first time, **Then** there is no visible freeze.
4. **Given** a fight of 4 with effects from everybody, **When** several specials overlap, **Then** the image stays at 60 frames per second.
5. **Given** a screen that is not a multiple of 60 Hz, **When** the camera turns, **Then** the movement looks even, without small jumps.
6. **Given** a hitch the user reported, **When** the work ends, **Then** its cause is written down together with the measure that shows
   it is gone.

---

### User Story 3 - Lighter models that look the same (Priority: P2)

Fighters, weapons, beasts and maps have fewer polygons, and during a fight the player does not notice the difference.

**Why this priority**: it was asked for and it lowers the work of every frame, but it touches looks the user already approved, so it
comes after the gains that carry no visual risk.

**Independent Test**: put the old and the new model side by side, at fight distance and on the selection screen, and compare the
look and the triangle count.

**Acceptance Scenarios**:

1. **Given** a lighter fighter, **When** seen at fight distance, **Then** silhouette, face, colors and outline look the same as before.
2. **Given** a lighter fighter, **When** seen up close in the selection screen, **Then** the face looks the same and at most a small
   detail of the rest changed.
3. **Given** a lighter fighter, **When** it plays all its moves, **Then** cloth, hair and joints bend as well as before, without holes.
4. **Given** the first lighter fighter, **When** it is ready, **Then** the user sees before and after and approves it before the others
   are changed. The other eleven follow the same recipe without stopping, and the user checks them all together at the end.
5. **Given** a lighter model that the user does not like, **When** they refuse it, **Then** the approved model comes back whole.

### Edge Cases

- Screen slower than 60 Hz: the game follows the screen and the fight keeps its speed.
- Laptop on battery or in power saving mode: the fight keeps its speed even if frames are lost. The success criteria are measured
  plugged in.
- Window out of focus or minimized: it never draws more than when it is in front.
- First time the game opens after an update: any longer preparation happens on the opening loading screen, never in the middle of a fight.
  That opening may pass 10 seconds, and the screen says why.
- Loading screens must not turn hitches into a long wait (SC-005), and they keep moving while they load, so the game never looks stuck.
- Rematch with the same fighters and map: what is already loaded is not loaded again.
- Close camera (selection screen, entrance, final blow): faces are seen from near, so the polygons are taken from the rest of the body.
- Twins on screen: four copies of the heaviest fighter is the worst case for models and must be measured.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The game MUST draw at most 60 frames per second on every screen, whatever the refresh rate of the monitor.
- **FR-002**: Frames MUST come at even intervals, including on monitors whose rate is not a multiple of 60.
- **FR-003**: The first use of any power, special, effect, sound, map, screen or fighter model MUST NOT freeze the image, in the
  menus or in the fight.
- **FR-004**: The cost of the game MUST be measured before any change, in the same scenes used afterwards: duel, fight of 4, selection
  screen and menu, on every map.
- **FR-005**: Each optimization MUST have its gain measured. One that brings no measurable gain MUST be undone, except the lighter
  models, which the user asked for.
- **FR-006**: Optimizations MUST NOT change the fight: same inputs and same seed give the same result as before.
- **FR-007**: The time between pressing a button and seeing the reaction MUST stay within 50 ms with the new limit.
- **FR-008**: Fighters MUST have at most 32 thousand triangles each, weapons included.
- **FR-009**: Beasts, maps and effects MUST lose the polygons that nobody sees at fight distance; the plan sets a limit for each.
- **FR-010**: A lighter model MUST keep silhouette, face, colors, outline, animations and moving cloth of the approved one, with
  no difference at fight distance. Up close only small details outside the face may change.
- **FR-011**: Before anything is removed or replaced, the user MUST receive the list of what changes. The approved models MUST be kept.
- **FR-012**: No fighter, map, power, effect or sound may be removed to gain performance.
- **FR-013**: The game MUST have at most two loading screens: one when it opens and one before each fight. Going from one menu to another
  MUST NOT show any.
- **FR-014**: The cut MUST start with what is hardly seen: surfaces hidden under clothes or hair, inner sides, flat areas with more
  polygons than their shape needs, and tiny details that vanish at fight distance.

## Success Criteria *(mandatory)*

### Measurable Outcomes

Measured on the reference laptop at 1080p, plugged in.

- **SC-001**: On every screen, the average over any second is never above 61 frames.
- **SC-002**: The graphics chip uses at least 40% less energy than today in the same duel, and at least 30% less in a fight of 4.
- **SC-003**: In 10 full matches from a freshly opened game, covering the twelve fighters and all maps, at most 1 frame per minute
  arrives late (more than 25 ms after the previous one) and none takes more than 50 ms. It counts from the opening screen to the end
  of the match, menus and first seconds included, leaving out only the two loading screens.
- **SC-004**: Each fighter, weapons included, has at most 32 thousand triangles, about half of today.
- **SC-005**: The loading screen takes at most 10 seconds when the game opens and at most 5 seconds before a fight. Only an opening that has
  to prepare the effects again (new computer, update) may take longer. Going from one menu to
  another takes less than half a second.
- **SC-006**: Every existing test passes, and recorded matches end exactly as they did before.
- **SC-007**: The user plays for 15 minutes and says that the fans stopped bothering, that the hitches are gone and that the fighters
  still look right.

## Assumptions

- "Up to 60 fps" is a fixed limit for everybody. An option to choose another limit is out of scope.
- A graphics quality menu is out of scope: the game gets lighter for everybody, with the same look.
- Lower screen resolution is not used to reach the numbers.
- Half of the triangles is the author's proposal, since the user asked for fewer without a number.
- If a fighter cannot reach 32 thousand triangles without breaking FR-010, the look wins and the user is told.
- The energy targets are also proposals. They are checked against the first measurement and changed only with the user's agreement.
- The reference machine is the one in the constitution (RTX 3050 6 GB laptop, i5-13420H).
- Fan noise depends on room and laptop settings, so energy is what is measured and the user judges the noise.
- The work has three parts that can be delivered apart, in this order: limit and hitches, code, models.
- The models approved until now are the visual reference. New fighters made later follow the new triangle limit.
