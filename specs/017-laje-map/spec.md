# Feature Specification: Rooftop of Kites Map (Laje das Pipas)

**Feature Branch**: `001-duelo-arena` | **Created**: 2026-12-25

**Status**: Approved in advance by the user on the night of 2026-12-24

**Input**: User description (translated): "You are free to make a new map and a new character, alternate them until I tell you
to stop" and "you can make more without my prior approval, the same goes for maps".

Follows the rules every map already follows in [005-mapas](../005-mapas/spec.md), the weight limits of
[009-otimizacao](../009-otimizacao/spec.md) and the look of [014-estilo-dos-modelos](../014-estilo-dos-modelos/spec.md).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Fight on the rooftops of the hill (Priority: P1)

The player picks "Laje das Pipas" and fights in the golden end of the afternoon, on the flat roofs of a hillside neighbourhood,
on a Sunday of barbecue, loud music and a sky full of kites. An alley cuts the place in two.

**Why this priority**: it is the map itself.

**Independent Test**: pick the map, fight a bot, climb both houses, cross the alley and come back.

**Acceptance Scenarios**:

1. **Given** the map screen, **When** the player looks at the cards, **Then** the rooftop is there with its picture and name, and
   "surprise" may choose it.
2. **Given** the floor of the roofs, **When** the player wants to go up either house, **Then** a stairway or a double jump takes them there.
3. **Given** the alley, **When** the player wants to cross, **Then** they jump, dash or use one of the fixed crossings.
4. **Given** someone who falls in the alley, **When** they reach the street, **Then** they lose a little life and come back up, as in
   the other maps with gaps.
5. **Given** any object that looks solid, **When** a body or a shot hits it, **Then** it stops there.

### User Story 2 - Two rides (Priority: P2)

A giant kite, big enough to stand on, glides along the alley; a building-site cable lift crosses above it from house to house.

**Independent Test**: stand still on each one and watch where it takes the fighter.

**Acceptance Scenarios**:

1. **Given** the giant kite, **When** someone steps on it from either side, **Then** it carries them along the alley without dropping them.
2. **Given** the lift, **When** it stops at each end, **Then** it is level with the roof of the house, and one walks from one to the other.
3. **Given** someone standing on the floor under the lift, **When** it goes by, **Then** it passes over their head without touching them.

### User Story 3 - A place with its own face (Priority: P3)

**Acceptance Scenarios**:

1. **Given** a picture of the map without its name, **When** compared with the other eight, **Then** nobody mistakes it: it is the only
   one with a clear daytime sky.
2. **Given** a fight there, **When** looking up, **Then** at least ten kites of different colours move against the sky.
3. **Given** a fight there, **When** it is quiet, **Then** wind, a distant beat and birds are heard, lower than any hit.

### Edge Cases

- The round ends with someone on the kite or on the lift: they keep standing on it.
- Two fighters on the kite at the same time push each other as anywhere else.
- A bot whose target is across the alley crosses it; it does not fall again and again.
- The blue of the parry stays exclusive: the sky is turquoise to gold, water tanks and the pool are not strong blue.
- Fighters must stand out: the floor is a calm warm grey, the strong colours stay on walls and small things.

## Requirements *(mandatory)*

- **FR-001**: The map MUST fit 4 fighters, with at least 2.5 times the area of the coliseum and 6 start places.
- **FR-002**: Drawing and solid things MUST come from the same source.
- **FR-003**: The alley MUST be the only gap, MUST take less than one sixth of the ground, and MUST be narrow enough to cross with one
  jump at any point.
- **FR-004**: There MUST be at least two fixed crossings over the alley, away from each other.
- **FR-005**: The map MUST have at least two moving things that carry fighters.
- **FR-006**: The map MUST stay within 25 thousand triangles and use only its own models, made for this game.
- **FR-007**: No new rule of movement.
- **FR-008**: Nothing in it may name or explain the characters. Text MUST be in Brazilian Portuguese. No real place, brand or person.

## Success Criteria *(mandatory)*

- **SC-001**: 200 bot matches end without anybody stuck in a solid thing or outside the map.
- **SC-002**: With 4 fighters at 1080p the map keeps 60 frames per second, with no frame above 25 ms after the start.
- **SC-003**: In 60 matches of all against all, each start place wins between 10% and 40%.
- **SC-004**: Bots fall in the alley less than once per minute each.
- **SC-005**: The user plays there and approves.

## Assumptions

- The other maps, the rules and the balance do not change.
- It enters after the ship in the list of maps.
