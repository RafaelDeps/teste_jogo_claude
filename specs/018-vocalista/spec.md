# Feature Specification: Vocalista, the Metal Singer

**Feature Branch**: `001-duelo-arena` | **Created**: 2026-12-25

**Status**: Idea approved by the user on the night of 2026-12-24; the details below are the author's and the user still has to
play with him.

**Input**: User description (translated): "a metal singer who spends his own life to hit harder and gets it back by hitting".

Follows the kit of [001](../001-duelo-arena/spec.md), FR-001 to FR-006 of [006](../006-elenco/spec.md), own status
([007](../007-status-proprios/spec.md)), weight ([009](../009-otimizacao/spec.md)), parry
([010](../010-parry-rework/spec.md)), seven combos by order and rhythm ([011](../011-rhythm-combos/spec.md)) and the look of
[014](../014-estilo-dos-modelos/spec.md).

## Who he is

A man of about 35, the tallest of the cast, lean and long, still and polite until he opens his mouth. Pale grey-lilac skin, long
black hair in big straight locks down to the waist with one white lock, a painted black band across the eyes that runs down in two
drips, thin beard, closed mouth. Long sleeveless coat in black leather with the collar up and torn tails, bare chest with an iron
throat piece (a gorget made of amplifier mesh), studded bracelets up to the elbow, trousers laced in blood red, heavy platform
boots. **The microphone stand** is his weapon: tall, wrought iron, three clawed feet and a cross bar at the top, with the
microphone tied on by its cable. His voice is seen: dark red rings with bone-white edges. The reference is only a mood: no band,
logo, singer or face paint of anybody else.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Bleed to hit, hit to heal (Priority: P1)

Every power costs life. The life spent stays on the bar, dark, as **owed life**: it makes him hit harder, and his hits bring it
back. What he does not bring back in time is lost.

**Independent Test**: use a power, watch the dark part of the bar, hit the enemy, watch the life come back.

**Acceptance Scenarios**:

1. **Given** any power, **When** it leaves, **Then** life goes down by its cost and the same amount appears as owed.
2. **Given** owed life, **When** he hits, **Then** a part of the damage comes back as life, never more than what is owed.
3. **Given** owed life, **When** he does not hit, **Then** it drains to nothing in a few seconds.
4. **Given** owed life, **When** he hits, **Then** the damage is higher, the more he owes, up to a limit.
5. **Given** very little life, **When** he uses a power, **Then** it leaves all the same and never defeats him.
6. **Given** a new round, **Then** nothing is owed.

### User Story 2 - The rest of the kit (Priority: P1)

| | Name | What it does |
|---|---|---|
| Power 1 | **Gutural** (growl) | a scream that opens like a cone in front of him, hits many times and throws at the end; he can turn slowly while it lasts |
| Power 2 | **Pedestal** (stand) / **Volta** | throws the stand like a spear; it stays stuck in the ground; the same button calls it back, and it brings along who is in the way |
| Power 3 | **Sangria** (bleeding) | spends a lot of life at once; the shock pushes everybody around him away |
| Passive | **Sangue na voz** (blood in the voice) | user story 1 |
| Special | **Muro da morte** (wall of death) | a line on the ground; two walls of ghostly fans run from both sides, carry who is in the way and crash in the middle |

**Acceptance Scenarios**:

1. **Given** a solid thing between them, **When** he screams or throws, **Then** it stops there.
2. **Given** the scream, **When** an enemy parries one of its hits, **Then** it stops and he is open.
3. **Given** the stand stuck in the ground, **When** nobody calls it for some seconds, **Then** it comes back by itself without hurting.
4. **Given** the stand away from him, **When** he fights, **Then** all common hits and combos still work.
5. **Given** the line of the special, **When** the enemy leaves by the ends or jumps high, **Then** nothing touches them.
6. **Given** somebody carried by a wall, **When** the walls meet, **Then** they take the crash.

### User Story 3 - Seven combos (Priority: P2)

Head, boots, stand, microphone on the cable and voice, each with its own command, look and sound.

### Edge Cases

- The Sombra steals the special: the same walls; nothing owed, nothing healed for him.
- Healing never passes the life he started the round with.
- Life spent does not fill the special bar of anybody and does not count as damage.
- The wall drags somebody over a gap: allowed, like any throw; the fall counts for him.
- Solid things of the map stop who is carried, never the walls.
- He is defeated with the stand out: it disappears.
- Bots: do not spend when life is nearly over; scream at middle distance; call the stand back when the enemy is in the way.

## Requirements *(mandatory)*

- **FR-001**: FR-001 to FR-006 of 006-elenco MUST hold.
- **FR-002**: The owed life MUST be seen on the life bar itself, for him and for who fights against him.
- **FR-003**: The scream MUST warn for at least 14 steps; the line of the special MUST be seen for at least 40 steps.
- **FR-004**: He MUST NOT be able to defeat himself.
- **FR-005**: He MUST have exactly seven commands that obey the rules of 011.
- **FR-006**: Everything MUST be deterministic, like every rule.
- **FR-007**: Everything on the screen in Brazilian Portuguese; full blue stays only for the parry.

## Success Criteria *(mandatory)*

- **SC-001**: Tournament of bots, medium and hard: 38% to 62% overall and at most 70% against one.
- **SC-002**: Bots use each of the three powers and the return in at least half of the fights, and bring back at least a third of
  the life they spend.
- **SC-003**: His silhouette is told apart from the other fourteen.
- **SC-004**: 60 frames per second at 1080p with him in a fight of four, no frame above 25 ms after the loading.
- **SC-005**: The user plays, likes him, and says he is not a copy of anybody.

## Assumptions

- Name on the screen: VOCALISTA, until the user picks another. No lore.
- He appears with the TESTE label until the user approves him.
