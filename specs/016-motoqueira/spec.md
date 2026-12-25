# Feature Specification: Motoqueira, the Biker

**Feature Branch**: `001-duelo-arena` | **Created**: 2026-12-25

**Status**: Idea approved by the user on the night of 2026-12-24; the details below are the author's and the user still has to
play with her.

**Input**: User description (translated): "a biker who runs people over with her motorcycle and hits with a chain on fire".

Follows the kit of [001](../001-duelo-arena/spec.md), FR-001 to FR-006 of [006](../006-elenco/spec.md), own status
([007](../007-status-proprios/spec.md)), weight ([009](../009-otimizacao/spec.md)), parry
([010](../010-parry-rework/spec.md)), seven combos by order and rhythm ([011](../011-rhythm-combos/spec.md)) and the look of
[014](../014-estilo-dos-modelos/spec.md).

## Who she is

A woman of about 40, tall, broad and calm, who has more road than house. Copper hair in big locks thrown back by the wind and
held by riding goggles, brown skin, a scar through one eyebrow, closed mouth with a half smile. Short black leather jacket with
cream stripes, a chrome mudguard turned into a shoulder plate, leather chaps over jeans, boots with buckles, and a motorcycle
chain rolled on the right forearm, its links always hot. On her back, a wheel with wings. **The motorcycle**: long, low, chrome
and wine, with a wide back tyre, high handlebar and two exhaust pipes that spit fire; it comes when she whistles and is gone when
she lets go. The reference is only a mood: no brand, club, name or burning skull of anybody else.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Ride (Priority: P1)

The player gets on the motorcycle, steers it, runs people over and chooses how to stop.

**Independent Test**: ride across the arena with a curve, hit one enemy, stop with the spin.

**Acceptance Scenarios**:

1. **Given** the recharge ready, **When** the player uses **Arrancada** (burnout), **Then** after a warning she rides fast for up
   to 1.4 seconds, and the movement buttons steer her, in curves and never on the spot.
2. **Given** the ride, **When** she touches an enemy, **Then** the enemy is thrown and she goes on; each one is hit once.
3. **Given** the ride, **When** the player presses the same power, **Then** she brakes in a **Cavalo de pau** (spin) that hurts all
   around and sets them on fire.
4. **Given** the ride, **When** there is a wall or a gap ahead, **Then** she brakes before it and never falls by herself.
5. **Given** the ride, **When** an enemy defends, **Then** it stops there; **When** an enemy parries, **Then** she is open.
6. **Given** the ride, **When** she is hit, **Then** she falls off.

### User Story 2 - The rest of the kit (Priority: P1)

| | Name | What it does |
|---|---|---|
| Power 1 | **Arrancada** / **Cavalo de pau** | above |
| Power 2 | **Laço** (lasso) | the chain catches the first enemy ahead, sets them on fire and throws them to the side the player asks; without a side, brings them to her feet |
| Power 3 | **Empinada** (wheelie) | the front wheel goes up and stops shots from the front; then it falls on who is ahead |
| Passive | **Gasolina** (gasoline) | who is on fire suffers more with her, and each hit of hers keeps the fire going |
| Special | **Globo da morte** (globe of death) | after a mark on the ground, a steel globe closes around who is there; she rides on its walls running them over and bursts out |

**Acceptance Scenarios**:

1. **Given** a solid thing between them, **When** she throws the chain, **Then** it stops there.
2. **Given** the wheelie, **When** a shot comes from the front, **Then** it breaks on the wheel; from the back, it hits.
3. **Given** the mark of the globe, **When** the enemy leaves in time, **Then** no globe closes and she is left braking.
4. **Given** the globe closed, **When** it ends, **Then** everybody is standing on solid ground, outside any solid thing.
5. **Given** an enemy on fire, **When** she hits, **Then** the damage is higher and the fire lasts again.

### User Story 3 - Seven combos (Priority: P2)

Chain, wheel, handlebar and exhaust pipe: each combo ends with a piece of the motorcycle or with the chain, with its own command,
look and sound.

### Edge Cases

- The Sombra steals the special: the globe is the same; no gasoline for him.
- Two enemies inside the globe: both are held and hit.
- Enemy defeated in the middle of the globe, or she is defeated during the mark: it opens.
- Lasso on somebody who is in the air: catches if it touches.
- Lasso towards a gap: allowed, like any throw; the fall counts for her.
- Bots: ride when far or when the enemy is recovering; brake with the spin beside them; never ride against a gap.

## Requirements *(mandatory)*

- **FR-001**: FR-001 to FR-006 of 006-elenco MUST hold.
- **FR-002**: The motorcycle MUST be seen at least 12 steps before it can hit.
- **FR-003**: Steering MUST be limited: a half turn takes at least 0.8 second.
- **FR-004**: The mark of the globe MUST be seen for at least 40 steps before it closes.
- **FR-005**: She MUST have exactly seven commands that obey the rules of 011.
- **FR-006**: Everything MUST be deterministic, like every rule.
- **FR-007**: Body and motorcycle together MUST stay within the triangle limit of a fighter.
- **FR-008**: Everything on the screen in Brazilian Portuguese; full blue stays only for the parry.

## Success Criteria *(mandatory)*

- **SC-001**: Tournament of bots, medium and hard: 38% to 62% overall and at most 70% against one.
- **SC-002**: Bots use each of the three powers and the spin in at least half of the fights.
- **SC-003**: Her silhouette is told apart from the other thirteen, standing and riding.
- **SC-004**: 60 frames per second at 1080p with her in a fight of four, no frame above 25 ms after the loading.
- **SC-005**: The user plays, likes her, and says she is not a copy of anybody.

## Assumptions

- Name on the screen: MOTOQUEIRA, until the user picks another. No lore.
- She appears with the TESTE label until the user approves her.
