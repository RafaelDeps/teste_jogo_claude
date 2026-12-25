# Feature Specification: Craque, the Street Footballer

**Feature Branch**: `001-duelo-arena` | **Created**: 2026-12-25

**Status**: Idea by the author, allowed by the user on the night of 2026-12-24 ("more characters without my approval first"). The
user still has to play with him.

**Input**: a street footballer whose ball stays alive in the arena: it bounces on the walls, falls, rolls, and he runs after it.

Follows the kit of [001](../001-duelo-arena/spec.md), FR-001 to FR-006 of [006](../006-elenco/spec.md), own status
([007](../007-status-proprios/spec.md)), weight ([009](../009-otimizacao/spec.md)), parry
([010](../010-parry-rework/spec.md)), seven combos by order and rhythm ([011](../011-rhythm-combos/spec.md)) and the look of
[014](../014-estilo-dos-modelos/spec.md).

## Who he is

A man of about 24, lean, strong legs, light on his feet, who smiles with the corner of the mouth because he already knows what comes
next. Brown skin, short curly hair bleached in a high block with shaved sides, a shaved line in one eyebrow, thin goatee. Loose
sleeveless shirt in lime and wine stripes with the collar up, wide shorts, one long sock up and the other fallen, a shin guard worn
over the sock held by tape, worn street boots, taped wrist, a cord with a whistle. **The ball** is old, patched with leather and
tape, and leaves a hot trail when he kicks it. No club, brand, number of anybody or real player.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - The ball is alive (Priority: P1)

There is one ball. He kicks it, it hits, bounces on walls and stays in the arena. Where it is decides what he can do next.

**Independent Test**: kick at a wall, see it come back; run to it and kick again.

**Acceptance Scenarios**:

1. **Given** the ball with him, **When** he uses power 1, **Then** it flies straight at who he looks at.
2. **Given** a flying ball, **When** it meets a wall, **Then** it bounces, turns a little towards the nearest enemy and hits harder,
   up to three bounces.
3. **Given** a hit or a defended kick, **When** the ball touches the enemy, **Then** it jumps up and falls near, without hurting.
4. **Given** a parried kick, **When** the enemy parries, **Then** the ball flies back and can hurt him.
5. **Given** a loose ball close to him, **When** he uses power 1, **Then** he runs to it and kicks it at once, harder if it is in the
   air (a bicycle kick).
6. **Given** a loose ball too far, **When** he uses power 1, **Then** he whistles and it comes back to his foot.
7. **Given** a loose ball, **When** he touches it, **Then** it is his again and power 1 is ready at once.
8. **Given** a ball forgotten or fallen from the map, **Then** it comes back to him by itself.

### User Story 2 - The rest of the kit (Priority: P1)

| | Name | What it does |
|---|---|---|
| Power 1 | **Chutão** (big kick) / **De primeira** / **Assobio** | user story 1 |
| Power 2 | **Carrinho** (slide tackle) | a long low slide that throws the enemy up; shots pass over him; if he slides into the loose ball, he kicks it ahead |
| Power 3 | **Balão** (high ball) | the ball, wherever it is, goes up and falls on the marked place; it bounces high after |
| Passive | **Bola viva** (live ball) | user story 1 |
| Special | **Golaço** (great goal) | a goal rises behind the enemy; after the run-up a huge ball takes who is on the line into the net |

**Acceptance Scenarios**:

1. **Given** the slide, **When** the enemy is in the air or a shot comes at chest height, **Then** neither touches the other.
2. **Given** the high ball, **When** it is on its way, **Then** the place is marked for at least 40 steps.
3. **Given** the ball coming down, **When** he kicks it before it lands, **Then** the mark disappears and it flies at the enemy.
4. **Given** the special, **When** the enemy leaves the line or jumps high in the run-up, **Then** nothing touches them.
5. **Given** somebody carried by the ball, **When** it reaches the net, **Then** they take the great hit.

### User Story 3 - Seven combos (Priority: P2)

Juggling, step-overs, heel, volley, header and bicycle kick, each with its own command, look and sound.

### Edge Cases

- A combo that uses the ball brings it to him; every common hit works without it.
- He is defeated with the ball out: it disappears. New round: the ball is with him.
- The ball on something that moves goes along with it; over a gap it falls and comes back to him.
- Two of them: each one only touches his own ball.
- The Sombra steals the special: the same goal and huge ball; no ball stays with him.
- He never stops inside a wall or over a gap because he ran after the ball.
- Bots: go after the loose ball, kick it at once when it is near, whistle when it is far.

## Requirements *(mandatory)*

- **FR-001**: FR-001 to FR-006 of 006-elenco MUST hold.
- **FR-002**: Whether the ball hurts now MUST be told at a glance: hot with a trail, or dull.
- **FR-003**: He MUST always know where his ball is: a light sign over it when it is loose.
- **FR-004**: The line and the goal of the special MUST be seen for at least 40 steps before the ball leaves.
- **FR-005**: He MUST have exactly seven commands that obey the rules of 011.
- **FR-006**: Everything MUST be deterministic, like every rule.
- **FR-007**: Everything on the screen in Brazilian Portuguese; full blue stays only for the parry.

## Success Criteria *(mandatory)*

- **SC-001**: Tournament of bots, medium and hard: 38% to 62% overall and at most 70% against one.
- **SC-002**: Bots use the three powers and the first-time kick in at least half of the fights.
- **SC-003**: His silhouette is told apart from the other fifteen.
- **SC-004**: 60 frames per second at 1080p with him in a fight of four, no frame above 25 ms after the loading.
- **SC-005**: The user plays, likes him, and says he is not a copy of anybody.

## Assumptions

- Name on the screen: CRAQUE, until the user picks another. No lore.
- He appears with the TESTE label until the user approves him.
