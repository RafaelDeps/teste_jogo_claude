# Feature Specification: Forgotten Greenhouse Map (Estufa Esquecida)

**Feature Branch**: `001-duelo-arena` | **Created**: 2026-12-25

**Status**: Approved in advance by the user on the night of 2026-12-24

**Input**: User description (translated): "You are free to make a new map and a new character, alternate them until I tell you
to stop" and "you can make more without my prior approval, the same goes for maps".

Follows the rules every map already follows in [005-mapas](../005-mapas/spec.md), the weight limits of
[009-otimizacao](../009-otimizacao/spec.md) and the look of [014-estilo-dos-modelos](../014-estilo-dos-modelos/spec.md).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Fight inside the greenhouse (Priority: P1)

The player picks "Estufa Esquecida" and fights in the morning, inside a huge iron-and-glass greenhouse that nobody has looked after for
decades. The plants grew out of proportion and took over: mushrooms as big as cars, a flower that lifts people, plants with teeth. A round
pond surrounds an island in the middle.

**Independent Test**: pick the map, fight a bot, cross the pond, go up to the iron walkway and come back.

**Acceptance Scenarios**:

1. **Given** the map screen, **When** the player looks at the cards, **Then** the greenhouse is there with its picture and name, and
   "surprise" may choose it.
2. **Given** the floor, **When** the player wants to reach the walkway, **Then** there are at least three ways: stairs, mushrooms and the flower.
3. **Given** the pond, **When** the player wants to cross at any point, **Then** one jump is enough.
4. **Given** someone who falls in the water, **When** they sink, **Then** they lose a little life and come back up, as in the other maps with gaps.
5. **Given** any object that looks solid, **When** a body or a shot hits it, **Then** it stops there.

### User Story 2 - Two rides (Priority: P2)

Giant water lilies go round the island like a carousel. In the middle of the island, a giant flower rises to the walkway and comes back down.

**Acceptance Scenarios**:

1. **Given** a water lily, **When** someone steps on it, **Then** it carries them round the island without dropping them, passing under the walkway.
2. **Given** the flower, **When** it is down, **Then** one steps on it walking; **When** it is up, **Then** it closes the gap in the walkway.
3. **Given** the flower coming down, **When** someone is beside it, **Then** nobody is caught underneath.

### User Story 3 - A place with its own face (Priority: P3)

**Acceptance Scenarios**:

1. **Given** a picture of the map without its name, **When** compared with the other nine, **Then** nobody mistakes it: it is the only one
   taken by plants, and the only one in pale green morning light.
2. **Given** a fight there, **When** looking around, **Then** toothed plants sway and snap outside the reach of the fight.
3. **Given** a fight there, **When** it is quiet, **Then** drips, frogs, insects and birds are heard, lower than any hit.

### Edge Cases

- The round ends with someone on a water lily or on the flower: they keep standing on it.
- Two water lilies never touch each other.
- A bot whose target is on the island crosses the pond; it does not fall again and again.
- The blue of the parry stays exclusive: the water is dark green, no blue flower.
- Fighters must stand out: pale calm floor, the dark greens and the strong flowers stay on the walls and on the big plants.
- The toothed plants are scenery: they never hit, so that nobody expects it to be an attack.

## Requirements *(mandatory)*

- **FR-001**: The map MUST fit 4 fighters, with at least 2.5 times the area of the coliseum and 6 start places.
- **FR-002**: Drawing and solid things MUST come from the same source.
- **FR-003**: The pond MUST be the only gap, MUST take less than one sixth of the ground, and MUST be narrow enough to cross with one jump at any point.
- **FR-004**: The walkway MUST cross the pond on both sides of the island, high enough for whoever passes below.
- **FR-005**: The map MUST have at least two different moving things that carry fighters.
- **FR-006**: The map MUST stay within 25 thousand triangles and use only its own models, made for this game.
- **FR-007**: No new rule of movement.
- **FR-008**: Nothing in it may name or explain the characters. Text MUST be in Brazilian Portuguese. No real place, brand or person.

## Success Criteria *(mandatory)*

- **SC-001**: 200 bot matches end without anybody stuck in a solid thing or outside the map.
- **SC-002**: With 4 fighters at 1080p the map keeps 60 frames per second, with no frame above 25 ms after the start.
- **SC-003**: In 60 matches of all against all, each start place wins between 10% and 40%.
- **SC-004**: Bots fall in the pond less than once per minute each.
- **SC-005**: The user plays there and approves.

## Assumptions

- The other maps, the rules and the balance do not change.
- It enters after the rooftop in the list of maps.
