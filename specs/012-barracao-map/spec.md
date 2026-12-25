# Feature Specification: Carnival Warehouse Map (Barracão)

**Feature Branch**: `001-duelo-arena` | **Created**: 2026-12-24

**Status**: Approved in advance by the user on the night of 2026-12-24

**Input**: User description (translated): "You are free to make a new map and a new character, alternate them until I tell you
to stop, and until then don't stop." and "you can make more without my prior approval, the same goes for maps".

Follows the rules every map already follows in [005-mapas](../005-mapas/spec.md) and the weight limits of
[009-otimizacao](../009-otimizacao/spec.md).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Fight among giant floats (Priority: P1)

The player picks "Barracão" and fights at night inside the old warehouse where a samba school builds its floats: a giant
jaguar, a fire serpent, a feathered throne and a tambourine the size of a stage, half finished, among paint and foam.

**Why this priority**: it is the map itself.

**Independent Test**: pick the map, fight a bot, climb every float and come down.

**Acceptance Scenarios**:

1. **Given** the map screen, **When** the player looks at the cards, **Then** the warehouse is there with its picture and
   name, and "surprise" may choose it.
2. **Given** a float, **When** the player jumps on it, **Then** they stand exactly where it is drawn, and each level can be
   reached with a jump or a double jump.
3. **Given** the serpent, **When** the player runs under one of its curves, **Then** they pass standing up, and can also run
   over its back.
4. **Given** any object that looks solid, **When** a body or a shot hits it, **Then** it stops there.

### User Story 2 - Floats that are alive (Priority: P2)

The mechanisms of the parade still work and change the fight.

**Independent Test**: stand still on each moving piece and watch where it takes the fighter.

**Acceptance Scenarios**:

1. **Given** the lift in the middle of the feathered float, **When** someone stands on it, **Then** it takes them from the
   deck up to a height that no double jump reaches from the ground, and back, without ever letting go of them.
2. **Given** someone beside the lift, **When** it goes up or down, **Then** nobody gets under it or stuck inside it.
3. **Given** the giant tambourine, **When** someone stands on it, **Then** it carries them around.
4. **Given** the jaguar, **When** nobody touches it, **Then** its head slowly goes up and down, as if breathing, and
   whoever is on it goes along.

### User Story 3 - A place with its own face (Priority: P3)

**Acceptance Scenarios**:

1. **Given** a picture of the map without its name, **When** compared with the other six, **Then** nobody mistakes it.
2. **Given** a fight there, **When** it is quiet, **Then** a far drum line is heard, lower than any hit.
3. **Given** a fight there, **When** looking around, **Then** paper confetti falls and the lights of the floats blink.

### Edge Cases

- The round ends with someone on the lift: they keep standing on it.
- Things left by powers on a moving piece follow the rule already used on the carousel.
- A bot whose target is on the lift: climbs the float and waits or attacks; never runs forever against a wall.
- The blue of the parry stays exclusive: no large strong blue surface in the map.

## Requirements *(mandatory)*

- **FR-001**: The map MUST fit 4 fighters, with at least 2.5 times the area of the coliseum and 6 start places.
- **FR-002**: Drawing and solid things MUST come from the same source.
- **FR-003**: There MUST be no gap to fall into: the ground is whole.
- **FR-004**: A lift that moves up and down MUST carry fighters in both directions without them leaving the ground.
- **FR-005**: The map MUST have at least three moving things, of which at least two change the fight.
- **FR-006**: The map MUST stay within 25 thousand triangles and use only its own models, made for this game.
- **FR-007**: Nothing in it may name or explain the characters, nor use the name, flag or symbol of a real samba school.
- **FR-008**: Text on the walls MUST be in Brazilian Portuguese.

## Success Criteria *(mandatory)*

- **SC-001**: 200 bot matches end without anybody stuck in a solid thing or outside the map.
- **SC-002**: With 4 fighters at 1080p the map keeps 60 frames per second, with no frame above 25 ms after the start.
- **SC-003**: In 60 matches of all against all, each start place wins between 10% and 40%.
- **SC-004**: A picture of the map is recognised without its name.
- **SC-005**: The user plays there and approves.

## Assumptions

- The other maps, the rules and the balance do not change.
- It enters after the port in the list of maps.
