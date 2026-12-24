# Feature Specification: Maps

**Feature Branch**: `001-duelo-arena` | **Created**: 2026-12-23

**Status**: Approved in advance by the user on the night of 2026-12-23

**Input**: User description (translated): "Create new maps. I want one on building roofs at night in a cyberpunk, somewhat
grindhouse city, and one on Japanese roofs. Make the maps bigger, to allow a mode with 4 fighters. Those are only
suggestions, make more besides them." Then approved: abandoned park, drive-in in the desert and port in the rain. A
moving train was turned down.

Depends on the camera of [004-mira-e-grupos](../004-mira-e-grupos/spec.md). The coliseum stays as the test map.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Fight across roofs (Priority: P1)

The player fights at night on city roofs of different heights, jumps the gaps between them, and falling costs a little
life instead of the round.

**Acceptance Scenarios**:

1. **Given** two roofs with a gap, **When** the player jumps or dashes across, **Then** they land on the other one.
2. **Given** a fall into a gap, **When** the fighter drops out of sight, **Then** they lose a little life, never the last
   of it, and come back standing on the last roof they stood on, safe for an instant.
3. **Given** a solid thing such as a water tank or a chimney, **When** someone walks into it, **Then** it stops them; low
   things are climbed by jumping, and shots break on it.
4. **Given** someone thrown against a solid thing, **When** they hit it, **Then** they bounce and take the wall damage,
   as on the wall of the coliseum.
5. **Given** a gap between the bot and its target, **When** the bot chases, **Then** it jumps over instead of falling.
6. **Given** a wall between the camera and the fighter, **When** the camera would enter it, **Then** it comes closer.

### User Story 2 - Choose where to fight (Priority: P1)

1. **Given** the selection screen, **When** the fighters are chosen, **Then** the player picks the map, or a surprise.
2. **Given** a rematch, **When** it starts, **Then** it is on the same map.

### User Story 3 - Five places with their own life (Priority: P2)

| Map | Look | What moves | What changes the fight |
|---|---|---|---|
| City roofs | rain, neon signs, wet and dirty concrete, billboards, cables | rain, blinking signs, flying traffic far away | gaps, three heights, water tanks |
| Japanese roofs | dark tiles, red wood, paper lanterns, a huge moon, cherry petals | petals, lanterns swinging | ridges higher than the edges, a bridge between two halls |
| Abandoned park | rusty ferris wheel, carousel, weeds, dead bulbs | the wheel and the carousel turn by themselves | the carousel carries whoever stands on it |
| Desert drive-in | old cars, big screen, snack bar, sunset | an old film on the screen | rows of cars to jump on and hide behind |
| Port in the rain | stacked containers, crane, floodlights, puddles | the crane swings a container | corridors, high ground, the load knocks people over |

### Edge Cases

- Thrown into a gap: same as falling; the combo ends.
- Things left by powers (paint, turret, stone, dice) rest on whatever roof is below; over a gap they are lost.
- Both fall in the same step: both come back, apart from each other.
- Standing on the edge: half of the body may hang out.

## Requirements *(mandatory)*

- **FR-001**: A map MUST be data: floors, solid things, limits, start places, moving things, price of a fall.
- **FR-002**: The drawing and the solid things MUST come from the same source, so nobody hits what is not seen.
- **FR-003**: Falling MUST cost life without ending the round and return the fighter to safe ground.
- **FR-004**: Every fighter, power and bot MUST work on every map.
- **FR-005**: The coliseum MUST play exactly as before.
- **FR-006**: Each map MUST fit 4 fighters and be at least 2.5 times the area of the coliseum.
- **FR-007**: Nothing in a map may name or explain the characters: there is no lore yet.

## Success Criteria *(mandatory)*

- **SC-001**: 200 bot matches per map end without anybody stuck inside a solid thing or lost below the map.
- **SC-002**: Medium bots fall less than 1 time per minute each, not counting being thrown.
- **SC-003**: Each map keeps 60 frames per second at 1080p with 4 fighters.
- **SC-004**: A picture of each map is recognised without its name.

## Assumptions

- Maps are made for this game. Free textures or sounds may be used and are registered in docs/CREDITOS.md.
