# Feature Specification: Ship in the Ice Map (Navio no Gelo)

**Feature Branch**: `001-duelo-arena` | **Created**: 2026-12-25

**Status**: Approved in advance by the user on the night of 2026-12-24

**Input**: User description (translated): "You are free to make a new map and a new character, alternate them until I tell you
to stop" and "you can make more without my prior approval, the same goes for maps".

Follows the rules every map already follows in [005-mapas](../005-mapas/spec.md), the weight limits of
[009-otimizacao](../009-otimizacao/spec.md) and the look of [014-estilo-dos-modelos](../014-estilo-dos-modelos/spec.md).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Fight around a ship broken in two (Priority: P1)

The player picks "Navio no Gelo" and fights at sunset on a frozen sea, around the "Teimosa", a red ship that insisted on
passing and broke in half: the stern sits flat, the bow points up, and a fallen mast joins the two.

**Why this priority**: it is the map itself.

**Independent Test**: pick the map, fight a bot, climb both halves and come down.

**Acceptance Scenarios**:

1. **Given** the map screen, **When** the player looks at the cards, **Then** the ship is there with its picture and name,
   and "surprise" may choose it.
2. **Given** the ice, **When** the player wants to climb either half, **Then** a double jump or a walkway takes them there.
3. **Given** the broken middle, **When** the player runs through it, **Then** they cross from one side of the ship to the
   other at ground level, under the fallen mast.
4. **Given** the deck of the bow, **When** someone runs up it, **Then** the feet follow the slope.
5. **Given** any object that looks solid, **When** a body or a shot hits it, **Then** it stops there.

### User Story 2 - A lake that is alive (Priority: P2)

The hole the ship opened never froze again, and an old whale comes there to breathe.

**Independent Test**: stand still on each moving piece and watch where it takes the fighter.

**Acceptance Scenarios**:

1. **Given** the whale, **When** it comes up to breathe, **Then** its back rises out of the water, and whoever is on it
   goes up and down with it without falling.
2. **Given** the whale at its lowest, **When** someone is on it, **Then** they are still above the water.
3. **Given** the round slab of ice in the lake, **When** someone stands on it, **Then** it turns and carries them.
4. **Given** someone who falls in the water, **When** they sink, **Then** they lose a little life and come back to the ice, as in the
   other maps with gaps.

### User Story 3 - A place with its own face (Priority: P3)

**Acceptance Scenarios**:

1. **Given** a picture of the map without its name, **When** compared with the other seven, **Then** nobody mistakes it.
2. **Given** a fight there, **When** it is quiet, **Then** wind and cracking ice are heard, lower than any hit.
3. **Given** a fight there, **When** looking around, **Then** snow falls and penguins watch from outside.

### Edge Cases

- The round ends with someone on the whale: they keep standing on it.
- Things left by powers on a moving piece follow the rule already used on the carousel.
- A bot whose target is on the other side of the lake goes around or jumps; it does not fall again and again.
- The blue of the parry stays exclusive: ice is pearl and lilac, water is dark, and no large surface is strong blue.
- Fighters with light clothes must stand out against the snow: the ground is darker than the clothes.

## Requirements *(mandatory)*

- **FR-001**: The map MUST fit 4 fighters, with at least 2.5 times the area of the coliseum and 6 start places.
- **FR-002**: Drawing and solid things MUST come from the same source.
- **FR-003**: The lake MUST be the only gap, and MUST take less than one sixth of the ground.
- **FR-004**: The back of the whale MUST never go below the water, and MUST rise at least 0.8 m.
- **FR-005**: The map MUST have at least three moving things, of which at least two change the fight.
- **FR-006**: The map MUST stay within 25 thousand triangles and use only its own models, made for this game.
- **FR-007**: Walking on ice MUST feel like walking anywhere else: no slipping, no new rule.
- **FR-008**: Nothing in it may name or explain the characters. Text MUST be in Brazilian Portuguese.

## Success Criteria *(mandatory)*

- **SC-001**: 200 bot matches end without anybody stuck in a solid thing or outside the map.
- **SC-002**: With 4 fighters at 1080p the map keeps 60 frames per second, with no frame above 25 ms after the start.
- **SC-003**: In 60 matches of all against all, each start place wins between 10% and 40%.
- **SC-004**: Bots fall in the water less than once per minute each.
- **SC-005**: The user plays there and approves.

## Assumptions

- The other maps, the rules and the balance do not change.
- It enters after the warehouse in the list of maps.
