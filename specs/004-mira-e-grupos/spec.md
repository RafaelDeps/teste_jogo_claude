# Feature Specification: Free Aim, Lock-on and Fights of Four

**Feature Branch**: `001-duelo-arena` (same working branch)

**Created**: 2026-12-23

**Status**: Approved in advance by the user on the night of 2026-12-23

**Input**: User description (translated): "Change how the camera works. Fighters no longer keep aiming at each other: it
works like souls games, where you lock on an enemy and can switch between them. Make a mode with 4 fighters, everyone
for themselves or in teams, and teams do not have to be fair."

Changes the camera of [001-duelo-arena](../001-duelo-arena/spec.md) and the aiming of every fighter. Maps come in
[005-mapas](../005-mapas/spec.md).

## Clarifications

### Session 2026-12-23

- Q: How is an enemy locked on a laptop without a middle button? → A: Tab locks and unlocks; C, the wheel or two
  fingers on the touchpad switch enemy; the middle button does the same as Tab.
- Q: Where do attacks go? → A: locked, to the target, even diagonally in height; unlocked, where the camera looks.
- Q: Which formats? → A: the player plus 3 bots: free for all, 2 against 2, 1 against 3 and 1 against 2. The last team
  standing wins the round. Allies do not hurt each other. Online is left for later. The duel stays.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Look freely and lock on (Priority: P1)

The player turns the camera with the mouse, runs in any direction without facing the enemy, and locks on when they want
to stay on one enemy.

**Why this priority**: every other mode and map depends on it, and it changes how the whole game feels.

**Independent Test**: in a duel, run away with the back turned, turn, lock, circle the enemy and unlock.

**Acceptance Scenarios**:

1. **Given** no lock, **When** the mouse moves, **Then** the camera turns around the player and does not follow the enemy.
2. **Given** no lock, **When** the player walks, **Then** the fighter faces the way they walk.
3. **Given** no lock, **When** the player attacks or uses a power, **Then** the fighter turns to where the camera looks
   and the attack goes there, up and down included. A melee hit still turns to an enemy within arm's reach in front.
4. **Given** no lock, **When** Tab or the middle button is pressed, **Then** the enemy closest to the centre of the
   screen is locked, marked on screen, and the camera keeps them in view.
5. **Given** a lock, **When** the player walks, dashes or attacks, **Then** the fighter keeps facing the target and
   every power goes to them, in any direction and height, as before this change.
6. **Given** a lock, **When** Tab is pressed again, **Then** the lock ends without a jump of the camera.
7. **Given** a locked enemy is defeated and others are left, **When** it happens, **Then** the lock moves to the nearest
   one left.

---

### User Story 2 - Fights of four (Priority: P1)

The player picks a format and fights with 2 or 3 bots at the same time.

**Independent Test**: play one match of each format against easy bots.

**Acceptance Scenarios**:

1. **Given** the start screen, **When** the format is changed, **Then** it shows duel, free for all, 2x2, 1x3 and 1x2.
2. **Given** a format, **When** choosing fighters, **Then** the player picks their own and each bot's, or lets the game
   pick at random.
3. **Given** a free for all, **When** three fighters are down, **Then** the one standing wins the round.
4. **Given** a team format, **When** every member of a team is down, **Then** the other team wins the round, and allies
   that are down stay down until the next round.
5. **Given** a team format, **When** an attack or power passes through an ally, **Then** nothing happens to them.
6. **Given** several enemies inside one area attack, **When** it lands, **Then** each of them is hit once.
7. **Given** time runs out, **When** the round ends, **Then** the team with the larger share of its life left wins.
8. **Given** the player is down and an ally is still fighting, **When** the round goes on, **Then** the camera watches a
   fighter that is still standing.

---

### User Story 3 - Switch target quickly (Priority: P2)

**Acceptance Scenarios**:

1. **Given** a lock and more than one enemy standing, **When** C is pressed, **Then** the lock moves to the next enemy
   to the right on the screen, going around to the first.
2. **Given** a lock, **When** the wheel or two fingers on the touchpad move, **Then** the lock moves one enemy to the
   right or left, once per gesture, however many signals the gesture sends.
3. **Given** a controller, **When** the right stick is clicked, **Then** it locks and unlocks, and pushing it sideways
   while locked switches enemy.
4. **Given** no lock, **When** C or the wheel is used, **Then** the enemy closest to the centre is locked.

---

### User Story 4 - Read a crowded fight (Priority: P2)

**Acceptance Scenarios**:

1. **Given** more than two fighters, **When** the fight runs, **Then** every one has a name, a life bar and a colour,
   with allies on the player's side of the screen.
2. **Given** an enemy outside the screen, **When** they attack, **Then** an arrow at the edge shows from where.
3. **Given** the bots, **When** there is a free for all, **Then** they also fight each other instead of all going for
   the player.

### Edge Cases

- Unlocked and nobody on screen when Tab is pressed: the nearest standing enemy is locked and the camera turns to them.
- Locked when the round ends: the next round starts locked again. Loose: the camera faces the nearest enemy.
- The locked enemy leaves the screen behind a wall: the lock stays.
- Two fighters fall in the same step and nobody is left: a draw, as in the duel.
- The Gambler steals the special of the target; without a lock, of the enemy closest to where he looks.
- A defeated fighter's turret, paint and dice leave the arena with them.
- A special holds one target. The others can still hit whoever is using it only after it ends, as in the duel.

## Requirements *(mandatory)*

- **FR-001**: The fighter MUST face the target when locked and the walking direction when not.
- **FR-002**: Attacks and powers MUST aim at the target when locked and along the camera when not.
- **FR-003**: Locking MUST be available by Tab, middle button and right stick click; switching by C, wheel, two fingers
  and right stick.
- **FR-004**: One gesture of the wheel or touchpad MUST switch at most one enemy.
- **FR-005**: Camera turn speed MUST be adjustable in the pause menu.
- **FR-006**: A match MUST accept from 2 to 4 fighters in any division of teams.
- **FR-007**: Allies MUST NOT hurt, stop, slow or push each other's attacks.
- **FR-008**: Area attacks MUST hit every enemy inside them once per use; shots stop on the first enemy touched.
- **FR-009**: Every damage over time MUST credit whoever caused it.
- **FR-010**: The round MUST end when one team is left or time runs out; the match keeps its best of 3.
- **FR-011**: Bots MUST choose targets by themselves, spread between enemies, and work in every format.
- **FR-012**: Between two fighters with the same inputs, the result of a fight MUST be the same as before this feature.

## Success Criteria *(mandatory)*

- **SC-001**: Every fight between bots in the duel gives the same result as the one recorded before this change.
- **SC-002**: Locking and switching take effect in the next step after the press.
- **SC-003**: 500 random matches of four per format end without error, stuck state or fighter out of the arena.
- **SC-004**: 4 fighters with their powers keep 60 frames per second at 1080p.
- **SC-005**: In a free for all between equal bots, no seat wins more than 35% or less than 15% of the matches.

## Assumptions

- A round starts unlocked, with the camera already turned to the nearest enemy, and a hint on screen for the lock.
- Life and damage are the same in every format; uneven teams are the player's choice.
- One player on this computer; the rest are bots.
