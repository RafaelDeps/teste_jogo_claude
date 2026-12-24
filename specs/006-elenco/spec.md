# Feature Specification: Six New Fighters

**Feature Branch**: `001-duelo-arena` | **Created**: 2026-12-23

**Status**: Approved in advance by the user on the night of 2026-12-23

**Input**: User description (translated): "Make more characters. One that calls elemental beasts to attack the enemies; take
one summon away so she has a power that comes from her and does not depend only on them. I like the DJ. The characters
are all approved, you can make them straight in 3D in the new style."

Follows the kit format of [001-duelo-arena](../001-duelo-arena/spec.md) (3 powers, 1 passive, 1 special) and works in
[004-mira-e-grupos](../004-mira-e-grupos/spec.md) and [005-mapas](../005-mapas/spec.md).

## Style

Realistic cartoon with heroic proportions, own silhouette, worn clothes and asymmetry, like the four fighters already
approved. Not rounded, not hyper-realistic. Closed mouth and a slight smile on one side for the women.

## User Scenarios & Testing *(mandatory)*

Each story is one fighter, delivered whole: rules, bot, body, effects, sounds, entrance, taunt and victory. **Independent
Test** for all: win a duel against the medium bot with them and lose one against them.

### User Story 1 - A Invocadora (Priority: P1)

A hunter of about 60, tall and thin, patched fur coat, white braid, bell collars on her belt. A beast is born inside the
collar she throws on the floor.

1. **Bone Spear**: thrown by her, straight and fast, hurts on its own. It marks who it hits; her beasts go for the marked
   enemy and hurt them more.
2. **Lightning Wolf**: runs after the target, leaps and bites. Leaves after some seconds or when beaten.
3. **Ice Bear**: slow, stands between her and the enemy, takes shots in her place and swipes with cold that slows.
4. **Passive - Leash**: while a beast is out, she recovers the powers faster.
5. **Special - One Beast Only**: wolf and bear become a single storm beast that crosses the arena three times.
6. **Given** a beast in the arena, **When** an enemy hits it enough, **Then** it breaks and the power takes its full time.

### User Story 2 - O DJ (Priority: P2)

1. **Bass**: a ring on the floor that grows and pushes; it is jumped over.
2. **Scratch**: pulls the target back to where they were 2 seconds before, with an image that shows the place first.
3. **Speaker**: left on the floor, beats from time to time, and can be broken.
4. **Passive - On the Beat**: a hit that lands on the beat hurts more. The beat is shown on the floor ring.
5. **Special - Drop**: silence, everybody around slows down, then a blast in all directions.

### User Story 3 - O Ronin (Priority: P2)

An old man with a broken sword completed by a blade of light.

1. **Draw**: a fast step with a cut through the target's line, stopping behind them.
2. **Stance**: waits; a hit received inside it is returned as a cut that cannot be parried back.
3. **Crescent**: a wave of light that comes back to the hand and hits both ways.
4. **Passive - Edge**: a parry lights the blade; the next hit is stronger.
5. **Special - Thousand Cuts**: freezes the scene, cuts everyone in a line, and the damage comes when he sheathes.

### User Story 4 - A Campea (Priority: P2)

A huge former wrestler with an old belt.

1. **Grab**: short reach, cannot be blocked, can be dodged; holds and throws where she aims.
2. **Charge**: runs with armour for one hit and carries whoever is in front to a wall.
3. **Stomp**: jumps and falls on the point aimed, lifting everyone around.
4. **Passive - Crowd**: a thrown fighter who hits another one hurts both.
5. **Special - Finishing Move**: takes the target up into the air and drives them into the floor, with a shock around.

### User Story 5 - A Entregadora (Priority: P2)

Courier on neon skates, the fastest of all.

1. **Trail**: for some seconds her path burns whoever crosses it.
2. **Parcel**: thrown, sticks to the enemy or floor, explodes shortly after.
3. **Shortcut**: marks a place; used again, returns to it at once, leaving a cut on the way.
4. **Passive - Momentum**: the longer she runs without stopping, the faster and stronger the next hit.
5. **Special - Express Delivery**: goes through every enemy one after the other.

### User Story 6 - A Medica (Priority: P2)

Clandestine doctor with loaded syringes.

1. **Dart**: shot; poisons an enemy, heals an ally.
2. **Cloud**: a green flask; the smoke hurts enemies and heals allies and herself, slowly.
3. **Adrenaline**: on herself, or on the closest ally: faster, and the next hit cannot be interrupted.
4. **Passive - Diagnosis**: hurts more whoever is already poisoned.
5. **Special - Overdose**: every poison on the field bursts, and what it hurts comes back as life to her team.

### Edge Cases

- Special stolen by the Gambler: works with what he has (beasts are born for him, poison counts whoever put it).
- Two of the same fighter: each one's things belong to them.
- Map with gaps: beasts jump them; they are lost if they fall.

## Requirements *(mandatory)*

- **FR-001**: Each fighter MUST follow the checks of testes/regras/test_dados.gd and be used well by the bots.
- **FR-002**: Every power MUST give at least 8 steps of warning and a way out.
- **FR-003**: Each new state (slow, poison, mark, hold) MUST be seen on the body of who has it.
- **FR-004**: Slowing MUST NOT take more than 45% of the speed and never stack.
- **FR-005**: A hold MUST last less than 1 second and break if she is hit.
- **FR-006**: Bodies MUST have their own silhouette, no more than 65 thousand triangles and textures made for the game.

## Success Criteria *(mandatory)*

- **SC-001**: In 300 duels per pair between medium bots, no fighter wins more than 62% overall or 70% against one.
- **SC-002**: Still silhouettes of all fighters are told apart.
- **SC-003**: 60 frames per second at 1080p with four of the heaviest.

## Assumptions

- Names on screen are the ones above until the user picks others. No lore.
- Order: Invocadora first; then DJ, Ronin, Campea, Entregadora and Medica. If time ends, the rest waits.
